# =============================================================================
# WordPress HA - Standard Tier
# =============================================================================
# Production-ready WordPress with HA, CDN, WAF, backups, and monitoring.
# Estimated cost: ~$350-500/month
#
# What you get:
#   - VPC with 2 AZs, public + private + data subnets
#   - NAT Gateway (single) for private subnet internet access
#   - ALB (HTTPS) with ACM certificate
#   - ASG with 2-4 instances running WordPress + Nginx
#   - RDS MySQL Multi-AZ with Secrets Manager password
#   - EFS for shared wp-content/uploads across instances
#   - CloudFront CDN with caching for static assets
#   - WAF with WordPress-specific rules
#   - AWS Backup for RDS and EFS
#   - CloudWatch Alarms + SNS notifications
#   - Security groups (ALB, app, database, EFS)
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
  tier                = "standard"
  create_data_subnets = true
}

module "nat" {
  source = "../../../modules/regional/networking/nat"

  name                    = var.name
  environment             = var.environment
  tier                    = "standard"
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

module "sg_efs" {
  source = "../../../modules/regional/security/security-group"

  name        = "${var.name}-efs"
  environment = var.environment
  vpc_id      = module.vpc.id
  type        = "custom"
  description = "EFS access for WordPress instances"

  ingress_rules = [
    {
      description              = "NFS from app instances"
      from_port                = 2049
      to_port                  = 2049
      protocol                 = "tcp"
      source_security_group_id = module.sg_app.id
    }
  ]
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
  enable_https             = true
  certificate_arn          = var.certificate_arn
  http_to_https_redirect   = true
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
  multi_az                    = true
  backup_retention_period     = 7
  subnet_ids                  = module.vpc.data_subnet_ids
  security_group_ids          = [module.sg_db.id]
  skip_final_snapshot         = false
}

# =============================================================================
# Shared Storage (EFS)
# =============================================================================

module "efs" {
  source = "../../../modules/regional/storage/efs"

  name                              = var.name
  environment                       = var.environment
  vpc_id                            = module.vpc.id
  subnet_ids                        = module.vpc.private_subnet_ids
  allowed_security_group_ids        = [module.sg_app.id]
  lifecycle_policy_transition_to_ia = "AFTER_30_DAYS"

  access_points = {
    uploads = {
      posix_user = {
        uid = 101
        gid = 101
      }
      root_directory = {
        path = "/uploads"
        creation_info = {
          owner_uid   = 101
          owner_gid   = 101
          permissions = "0755"
        }
      }
    }
  }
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
  min_size           = 2
  max_size           = 4
  desired_capacity   = 2
  enable_cpu_scaling = true
  cpu_target_value   = 70
  target_group_arns  = [module.tg.arn]
  user_data          = local.user_data

  iam_role_policies = [
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    "arn:aws:iam::aws:policy/AmazonElasticFileSystemClientReadWriteAccess",
    aws_iam_policy.secrets_access.arn,
  ]

  depends_on = [module.nat]
}

# =============================================================================
# CDN (CloudFront)
# =============================================================================

module "cdn" {
  source = "../../../modules/global/cdn/cloudfront-alb"

  name                   = var.name
  environment            = var.environment
  alb_domain_name        = module.alb.dns_name
  origin_protocol_policy = "http-only"
  aliases                = var.domain_aliases
  certificate_arn        = var.cloudfront_certificate_arn
}

# =============================================================================
# WAF
# =============================================================================

module "waf" {
  source = "../../../modules/regional/security/waf"

  name                   = var.name
  environment            = var.environment
  tier                   = "standard"
  scope                  = "REGIONAL"
  resource_arns          = [module.alb.arn]
  enable_wordpress_rules = true
}

# =============================================================================
# Monitoring
# =============================================================================

module "sns_alarms" {
  source = "../../../modules/regional/messaging/sns-topic"

  name         = "${var.name}-alarms"
  environment  = var.environment
  display_name = "WordPress Alarms"

  subscriptions = var.alarm_email != null ? [
    {
      protocol = "email"
      endpoint = var.alarm_email
    }
  ] : []
}

module "alarms" {
  source = "../../../modules/regional/observability/cloudwatch-alarms"

  name          = var.name
  environment   = var.environment
  alarm_actions = [module.sns_alarms.arn]

  alb_alarms = {
    wordpress = {
      alb_arn_suffix           = module.alb.arn_suffix
      target_group_arn_suffix  = module.tg.arn_suffix
      unhealthy_host_threshold = 1
      target_5xx_threshold     = 10
    }
  }
}

# =============================================================================
# Backups
# =============================================================================

module "backup_vault" {
  source = "../../../modules/regional/security/backup-vault"

  name        = var.name
  environment = var.environment
}

module "backup_plan" {
  source = "../../../modules/regional/security/backup-plan"

  name        = var.name
  environment = var.environment
  vault_name  = module.backup_vault.name

  selections = [
    {
      name      = "wordpress-data"
      resources = [module.rds.arn, module.efs.arn]
    }
  ]
}

# =============================================================================
# User Data
# =============================================================================

locals {
  wp_url = var.domain_name != null ? "https://${var.domain_name}" : "https://${module.cdn.domain_name}"

  user_data = <<-EOF
    #!/bin/bash
    set -euxo pipefail

    # --- Install packages ---
    dnf install -y nginx php8.2-fpm php8.2-mysqlnd php8.2-gd php8.2-xml \
      php8.2-mbstring php8.2-curl php8.2-zip php8.2-intl unzip amazon-efs-utils

    # --- Mount EFS for shared uploads ---
    mkdir -p /var/www/wordpress/wp-content/uploads
    mount -t efs -o tls ${module.efs.id}:/ /var/www/wordpress/wp-content/uploads
    echo "${module.efs.id}:/ /var/www/wordpress/wp-content/uploads efs _netdev,tls 0 0" >> /etc/fstab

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
    define('WP_HOME', '${local.wp_url}');
    define('WP_SITEURL', '${local.wp_url}');
    PHPEOF

    # --- Install WordPress (only first instance) ---
    if ! sudo -u nginx wp core is-installed 2>/dev/null; then
      sudo -u nginx wp core install \
        --url="${local.wp_url}" \
        --title="${var.site_title}" \
        --admin_user="${var.wp_admin_user}" \
        --admin_password="${var.wp_admin_password}" \
        --admin_email="${var.wp_admin_email}" \
        --skip-email
    fi

    # --- Set EFS uploads ownership ---
    chown -R nginx:nginx /var/www/wordpress/wp-content/uploads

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
