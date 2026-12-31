# =============================================================================
# WordPress HA - Starter Tier
# =============================================================================
# Single-instance WordPress with ALB and RDS MySQL.
# Estimated cost: ~$80-100/month (t3.small + db.t3.micro + NAT Gateway)
#
# What you get:
#   - VPC with 2 AZs, public + private + data subnets
#   - NAT Gateway (single) for private subnet internet access
#   - ALB (HTTP) with health check
#   - 1x t3.small instance running WordPress + Nginx
#   - RDS MySQL (single-AZ) with Secrets Manager password
#   - Security groups (ALB, app, database)
#
# What's NOT included (upgrade to standard tier):
#   - No HTTPS on ALB (no ACM certificate)
#   - No HA (single instance, single-AZ database)
#   - No CDN (CloudFront)
#   - No WAF
#   - No automated backups
#   - No monitoring/alarms
#   - No shared storage (EFS)
# =============================================================================

terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# =============================================================================
# Networking
# =============================================================================

module "vpc" {
  source = "../../../modules/regional/networking/vpc"

  name                = var.name
  environment         = var.environment
  tier                = "starter"
  create_data_subnets = true
}

module "nat" {
  source = "../../../modules/regional/networking/nat"

  name                    = var.name
  environment             = var.environment
  tier                    = "starter"
  vpc_id                  = module.vpc.id
  public_subnet_ids       = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.private_route_table_ids
}

# =============================================================================
# Security Groups
# =============================================================================

module "sg_alb" {
  source = "../../../modules/regional/security/security-group"

  name        = "${var.name}-alb"
  environment = var.environment
  vpc_id      = module.vpc.id
  type        = "alb"
}

module "sg_app" {
  source = "../../../modules/regional/security/security-group"

  name                      = "${var.name}-app"
  environment               = var.environment
  vpc_id                    = module.vpc.id
  type                      = "app"
  app_port                  = 80
  source_security_group_ids = [module.sg_alb.id]
}

module "sg_db" {
  source = "../../../modules/regional/security/security-group"

  name                      = "${var.name}-db"
  environment               = var.environment
  vpc_id                    = module.vpc.id
  type                      = "database"
  database_engine           = "mysql"
  source_security_group_ids = [module.sg_app.id]
}

# =============================================================================
# Load Balancer
# =============================================================================

module "alb" {
  source = "../../../modules/regional/load-balancing/alb"

  name                     = var.name
  environment              = var.environment
  vpc_id                   = module.vpc.id
  subnet_ids               = module.vpc.public_subnet_ids
  security_group_ids       = [module.sg_alb.id]
  enable_https             = false
  http_to_https_redirect   = false
  default_action_type      = "forward"
  default_target_group_arn = module.tg.arn
}

module "tg" {
  source = "../../../modules/regional/load-balancing/target-group"

  name                = var.name
  environment         = var.environment
  vpc_id              = module.vpc.id
  port                = 80
  protocol            = "HTTP"
  health_check_path   = "/health"
  stickiness_enabled  = true
  stickiness_duration = 86400
}

# =============================================================================
# Database
# =============================================================================

module "rds" {
  source = "../../../modules/regional/data/rds-instance"

  name                        = var.name
  environment                 = var.environment
  engine                      = "mysql"
  engine_version              = "8.4"
  instance_class              = var.db_instance_class
  database_name               = var.database_name
  master_username             = "wpadmin"
  manage_master_user_password = true
  multi_az                    = false
  subnet_ids                  = module.vpc.data_subnet_ids
  security_group_ids          = [module.sg_db.id]
  skip_final_snapshot         = true
}

# =============================================================================
# IAM Policy for Secrets Manager Access
# =============================================================================

resource "aws_iam_policy" "secrets_access" {
  name        = "${var.name}-${var.environment}-secrets-access"
  description = "Allow EC2 instances to read RDS master password from Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "secretsmanager:GetSecretValue"
        Resource = module.rds.master_user_secret_arn
      }
    ]
  })
}

# =============================================================================
# Compute (ASG)
# =============================================================================

module "asg" {
  source = "../../../modules/regional/compute/ec2-asg"

  name               = var.name
  environment        = var.environment
  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.sg_app.id]
  instance_types     = [var.instance_type]
  min_size           = 1
  max_size           = 1
  desired_capacity   = 1
  target_group_arns  = [module.tg.arn]
  user_data          = local.user_data

  iam_role_policies = [
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    aws_iam_policy.secrets_access.arn,
  ]

  depends_on = [module.nat]
}

# =============================================================================
# User Data
# =============================================================================

locals {
  user_data = <<-EOF
    #!/bin/bash
    # No "set -x": it would write the passwords below to the instance log.
    set -euo pipefail

    # --- Install packages ---
    dnf install -y nginx php8.4-cli php8.4-fpm php8.4-mysqlnd php8.4-gd php8.4-xml \
      php8.4-mbstring php8.4-zip php8.4-intl tar gzip

    # --- Download WordPress ---
    cd /var/www
    curl -fsSL https://wordpress.org/latest.tar.gz | tar xz

    # PHP must run as the owner of the files, or uploads and updates fail
    chown -R nginx:nginx /var/www/wordpress /var/lib/php/session
    sed -i 's/^user = .*/user = nginx/; s/^group = .*/group = nginx/' /etc/php-fpm.d/www.conf

    # --- Install WP-CLI ---
    curl -fsSL -o /usr/local/bin/wp \
      https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
    chmod +x /usr/local/bin/wp

    # --- Database credentials ---
    # The secret that RDS manages is only trusted for the user and the password
    DB_CREDS=$(aws secretsmanager get-secret-value --region "${var.aws_region}" \
      --secret-id "${module.rds.master_user_secret_arn}" --query SecretString --output text)
    DB_USER=$(echo "$DB_CREDS" | python3 -c "import sys, json; print(json.load(sys.stdin)['username'])")
    DB_PASS=$(echo "$DB_CREDS" | python3 -c "import sys, json; print(json.load(sys.stdin)['password'])")

    # --- Configure WordPress ---
    cd /var/www/wordpress
    wp() { sudo -u nginx /usr/local/bin/wp "$@"; }

    # WP-CLI prints the answers to its prompts, hence /dev/null
    echo "$DB_PASS" | wp config create --prompt=dbpass \
      --dbname="${var.database_name}" --dbuser="$DB_USER" --dbhost="${module.rds.config.address}" > /dev/null
    wp config set WP_MEMORY_LIMIT 256M
    wp config set DISALLOW_FILE_EDIT true --raw

    # --- Install WordPress ---
    if ! wp core is-installed; then
      echo '${base64encode(var.wp_admin_password)}' | base64 -d | wp core install --prompt=admin_password \
        --url='http://${module.alb.dns_name}' \
        --title="$(echo '${base64encode(var.site_title)}' | base64 -d)" \
        --admin_user='${var.wp_admin_user}' \
        --admin_email='${var.wp_admin_email}' \
        --skip-email > /dev/null
    fi

    # --- Configure Nginx ---
    cat > /etc/nginx/conf.d/wordpress.conf <<'NGINXEOF'
    server {
        listen 80 default_server;
        root /var/www/wordpress;
        index index.php;

        client_max_body_size 64M;

        location = /health {
            return 200 'OK';
            add_header Content-Type text/plain;
        }

        location / {
            try_files $uri $uri/ /index.php?$args;
        }

        location ~ \.php$ {
            fastcgi_pass unix:/run/php-fpm/www.sock;
            fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
            include fastcgi_params;
        }

        location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
            expires 30d;
            add_header Cache-Control "public, immutable";
        }
    }
    NGINXEOF

    systemctl enable --now php-fpm nginx
  EOF
}
