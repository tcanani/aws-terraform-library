# =============================================================================
# Standalone Web App - Free Tier
# =============================================================================
# Absolute minimum cost setup (~$15-30/month) for personal projects, blogs,
# and learning. Uses the free tier with no database, no cache, and no
# observability to maximize AWS Free Tier usage.
#
# What you get:
#   - VPC with 1 AZ, public subnets only (no NAT Gateway = ~$32/month saved)
#   - ALB + 1x t3.micro instance (free tier eligible for 12 months)
#   - Security groups (ALB + app)
#
# What's disabled to save cost:
#   - No NAT Gateway (servers in public subnets)
#   - No RDS Aurora (use external DB or add DynamoDB separately)
#   - No ElastiCache Redis
#   - No CloudWatch alarms/dashboard
#   - No VPC flow logs
#
# To add a database later, set create_database = true and the free tier
# defaults will provision a minimal Aurora Serverless v2 (0.5 ACU).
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
# Standalone Web App Blueprint - Free Tier
# -----------------------------------------------------------------------------

module "webapp" {
  source = "../../blueprints/standalone-web-app"

  name        = var.name
  environment = var.environment
  tier        = "free"

  # Disable expensive components
  create_database      = false # Save ~$30+/month (Aurora Serverless minimum)
  create_cache         = false # Save ~$15/month (cache.t3.micro)
  create_observability = false # Save CloudWatch costs
  enable_flow_logs     = false # No VPC flow logs

  # Optional: Override defaults
  # ami_id        = "ami-0123456789abcdef0"
  # key_name      = "my-key"

  tags = {
    Example = "standalone-free"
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
  description = "ALB DNS name — point your browser here"
  value       = module.webapp.alb_dns_name
}

output "http_url" {
  description = "HTTP URL"
  value       = module.webapp.http_url
}

output "config" {
  description = "Resolved configuration summary"
  value       = module.webapp.config
}
