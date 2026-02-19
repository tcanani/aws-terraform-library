# =============================================================================
# Standalone Web App - Starter Tier
# =============================================================================
# Minimal setup for development. Uses the starter tier with no cache to keep
# costs low. Great for getting started quickly with a basic web application.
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

# -----------------------------------------------------------------------------
# Variables
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Project name"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}

# -----------------------------------------------------------------------------
# User Data - Install Nginx with health check endpoint
# -----------------------------------------------------------------------------
# Replace this with your own provisioning script in production.

locals {
  user_data = <<-EOF
    #!/bin/bash
    yum install -y nginx
    systemctl enable nginx
    systemctl start nginx

    # Health check endpoint
    echo "OK" > /usr/share/nginx/html/health

    # Info page (IMDSv2 requires token)
    TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
    INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
    LOCAL_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
    cat > /usr/share/nginx/html/index.html <<HTML
    <h1>${var.name} - ${var.environment}</h1>
    <p>Instance: $INSTANCE_ID</p>
    <p>IP: $LOCAL_IP</p>
    <p>Tier: starter</p>
    HTML
  EOF
}

# -----------------------------------------------------------------------------
# Standalone Web App Blueprint
# -----------------------------------------------------------------------------

module "webapp" {
  source = "../../blueprints/standalone-web-app"

  name        = var.name
  environment = var.environment
  tier        = "starter"

  # Bootstrap script — installs Nginx with a health check page
  user_data = local.user_data

  # Disable cache to save costs in dev
  create_cache = false

  # Optional: Override defaults
  # ami_id        = "ami-0123456789abcdef0"
  # instance_type = "t3.micro"
  # key_name      = "my-key"

  tags = {
    Example = "standalone-starter"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = module.webapp.vpc_id
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.webapp.alb_dns_name
}

output "http_url" {
  description = "HTTP URL"
  value       = module.webapp.http_url
}

output "database_endpoint" {
  description = "Database writer endpoint"
  value       = module.webapp.database_endpoint
}

output "database_secret_arn" {
  description = "Database credentials secret ARN"
  value       = module.webapp.database_secret_arn
}

output "config" {
  description = "Resolved configuration summary"
  value       = module.webapp.config
}
