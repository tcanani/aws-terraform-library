# =============================================================================
# WordPress HA - Standard Tier
# =============================================================================
# Production-ready WordPress with HA, CDN, WAF, backups, and monitoring.
# Estimated cost: ~$350-500/month
#
# What you get:
#   - VPC with 3 AZs, public + private + data subnets
#   - NAT gateways in 2 AZs for private subnet internet access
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
  enable_https             = var.certificate_arn != null
  certificate_arn          = var.certificate_arn
  http_to_https_redirect   = var.certificate_arn != null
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

  # The instances need the internet and the EFS mount targets when they start
  depends_on = [module.nat, module.efs]
}

# =============================================================================
# CDN (CloudFront)
# =============================================================================

module "cdn" {
  source = "../../../modules/global/cdn/cloudfront-alb"

  name            = var.name
  environment     = var.environment
  alb_domain_name = module.alb.dns_name
  aliases         = local.domain_aliases

  # CloudFront must use the protocol the load balancer serves. Over HTTP, the
  # redirect to HTTPS would send visitors back to CloudFront, in a loop.
  origin_protocol_policy = var.certificate_arn != null ? "https-only" : "http-only"
  certificate_arn        = var.cloudfront_certificate_arn

  # Pages are not cached: they change with the visitor's session
  ordered_cache_behaviors = [
    for extension in ["css", "js", "png", "jpg", "jpeg", "gif", "webp", "svg", "ico", "woff2"] : {
      path_pattern             = "*.${extension}"
      cache_policy_id          = aws_cloudfront_cache_policy.static.id
      origin_request_policy_id = "216adef6-5c7f-47e4-b989-5492eafa07d3" # AllViewer
    }
  ]
}

# Static files change address (?ver=) when they change, so the address is the key
resource "aws_cloudfront_cache_policy" "static" {
  name        = "${var.name}-${var.environment}-static"
  min_ttl     = 0
  default_ttl = 86400
  max_ttl     = 31536000

  parameters_in_cache_key_and_forwarded_to_origin {
    enable_accept_encoding_brotli = true
    enable_accept_encoding_gzip   = true

    cookies_config {
      cookie_behavior = "none"
    }
    headers_config {
      header_behavior = "none"
    }
    query_strings_config {
      query_string_behavior = "all"
    }
  }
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

  # This rule blocks bodies over 8 KB, which would refuse most images
  common_rules_to_count = ["SizeRestrictions_BODY"]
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
  # The main domain must be one of the names CloudFront answers for
  domain_aliases = distinct(concat(var.domain_name != null ? [var.domain_name] : [], var.domain_aliases))

  wp_url = var.domain_name != null ? "https://${var.domain_name}" : "https://${module.cdn.domain_name}"

  user_data = <<-EOF
    #!/bin/bash
    # No "set -x": it would write the passwords below to the instance log.
    set -euo pipefail

    # --- Install packages ---
    dnf install -y nginx php8.4-cli php8.4-fpm php8.4-mysqlnd php8.4-gd php8.4-xml \
      php8.4-mbstring php8.4-zip php8.4-intl tar gzip amazon-efs-utils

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

    # --- Mount EFS for shared uploads ---
    UPLOADS=/var/www/wordpress/wp-content/uploads
    mkdir -p "$UPLOADS"
    echo "${module.efs.id}:/ $UPLOADS efs _netdev,tls 0 0" >> /etc/fstab
    mount "$UPLOADS"
    chown nginx:nginx "$UPLOADS"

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
    wp config set WP_HOME '${local.wp_url}'
    wp config set WP_SITEURL '${local.wp_url}'

    # Visitors always reach CloudFront over HTTPS. Without this, wp-admin redirects forever.
    sed -i "1a \$_SERVER['HTTPS'] = 'on';" wp-config.php

    # --- Install WordPress, one instance at a time ---
    exec 9> "$UPLOADS/.install.lock"
    flock 9
    if ! wp core is-installed; then
      echo '${base64encode(var.wp_admin_password)}' | base64 -d | wp core install --prompt=admin_password \
        --url='${local.wp_url}' \
        --title="$(echo '${base64encode(var.site_title)}' | base64 -d)" \
        --admin_user='${var.wp_admin_user}' \
        --admin_email='${var.wp_admin_email}' \
        --skip-email > /dev/null
    fi
    flock -u 9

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
