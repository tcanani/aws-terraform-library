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
  engine_version              = "8.0"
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
    set -euxo pipefail

    # --- Install packages ---
    dnf install -y nginx php8.2-fpm php8.2-mysqlnd php8.2-gd php8.2-xml \
      php8.2-mbstring php8.2-curl php8.2-zip php8.2-intl unzip

    # --- Get DB credentials from Secrets Manager ---
    REGION=$(ec2-metadata --availability-zone | sed 's/placement: \(.*\).$/\1/')
    SECRET_ARN="${module.rds.master_user_secret_arn}"
    DB_CREDS=$(aws secretsmanager get-secret-value --secret-id "$SECRET_ARN" \
      --region "$REGION" --query SecretString --output text)
    DB_HOST=$(echo "$DB_CREDS" | python3 -c "import sys,json; print(json.loads(sys.stdin.read())['host'])")
    DB_USER=$(echo "$DB_CREDS" | python3 -c "import sys,json; print(json.loads(sys.stdin.read())['username'])")
    DB_PASS=$(echo "$DB_CREDS" | python3 -c "import sys,json; print(json.loads(sys.stdin.read())['password'])")
    DB_NAME="${var.database_name}"

    # --- Download WordPress ---
    cd /var/www
    curl -sO https://wordpress.org/latest.tar.gz
    tar xzf latest.tar.gz && rm latest.tar.gz
    chown -R nginx:nginx wordpress

    # --- Install WP-CLI ---
    curl -sO https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
    chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp

    # --- Configure WordPress ---
    cd /var/www/wordpress
    sudo -u nginx wp config create \
      --dbname="$DB_NAME" --dbuser="$DB_USER" --dbpass="$DB_PASS" --dbhost="$DB_HOST" \
      --extra-php <<'PHPEOF'
    define('WP_MEMORY_LIMIT', '256M');
    define('DISALLOW_FILE_EDIT', true);
    PHPEOF

    # --- Install WordPress ---
    sudo -u nginx wp core install \
      --url="http://${module.alb.dns_name}" \
      --title="${var.site_title}" \
      --admin_user="${var.wp_admin_user}" \
      --admin_password="${var.wp_admin_password}" \
      --admin_email="${var.wp_admin_email}" \
      --skip-email

    # --- Configure Nginx ---
    cat > /etc/nginx/conf.d/wordpress.conf <<'NGINXEOF'
    server {
        listen 80;
        server_name _;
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

    rm -f /etc/nginx/conf.d/default.conf
    systemctl enable --now php-fpm nginx
  EOF
}
