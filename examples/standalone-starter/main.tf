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
# Standalone Web App Blueprint
# -----------------------------------------------------------------------------

module "webapp" {
  source = "../../blueprints/standalone-web-app"

  name        = var.name
  environment = var.environment
  tier        = "starter"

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
