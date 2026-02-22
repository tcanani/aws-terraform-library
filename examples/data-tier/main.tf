# =============================================================================
# Data Tier Composition
# =============================================================================
# Provisions Aurora PostgreSQL and ElastiCache Redis with secrets management.
# Requires an existing VPC with data subnets and a security group.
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
  default     = "production"
}

variable "tier" {
  description = "Infrastructure tier"
  type        = string
  default     = "standard"
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "data_subnet_ids" {
  description = "Data subnet IDs for database and cache"
  type        = list(string)
}

variable "database_security_group_id" {
  description = "Security group ID for database access"
  type        = string
}

# -----------------------------------------------------------------------------
# Data Tier Composition
# -----------------------------------------------------------------------------

module "data" {
  source  = "app.terraform.io/canani/composition-data-tier/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # Networking
  vpc_id                     = var.vpc_id
  data_subnet_ids            = var.data_subnet_ids
  database_security_group_id = var.database_security_group_id

  # Database
  database_name            = "myapp_db"
  database_engine          = "aurora-postgresql"
  database_master_username = "dbadmin"

  # Cache
  create_cache = true

  # Optional: Override tier defaults
  # database_instance_class = "db.r6g.large"
  # database_instance_count = 2
  # database_serverless     = true
  # cache_node_type         = "cache.r6g.large"
  # cache_cluster_mode      = true

  tags = {
    Example = "data-tier"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "database_endpoint" {
  description = "Database writer endpoint"
  value       = module.data.database_endpoint
}

output "database_reader_endpoint" {
  description = "Database reader endpoint"
  value       = module.data.database_reader_endpoint
}

output "database_port" {
  description = "Database port"
  value       = module.data.database_port
}

output "database_name" {
  description = "Database name"
  value       = module.data.database_name
}

output "database_secret_arn" {
  description = "Database credentials secret ARN"
  value       = module.data.database_secret_arn
}

output "cache_endpoint" {
  description = "Cache primary endpoint"
  value       = module.data.cache_endpoint
}

output "cache_port" {
  description = "Cache port"
  value       = module.data.cache_port
}

output "cache_secret_arn" {
  description = "Cache credentials secret ARN"
  value       = module.data.cache_secret_arn
}

output "config" {
  description = "Resolved data tier configuration"
  value       = module.data.config
}
