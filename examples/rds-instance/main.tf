# =============================================================================
# RDS PostgreSQL Instance Example
# =============================================================================
# Demonstrates a standalone RDS PostgreSQL instance with Multi-AZ deployment.
# Creates a PostgreSQL 16 database with managed credentials via Secrets
# Manager, encryption at rest, and automated backups.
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
  default     = "example"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}

variable "tier" {
  description = "Infrastructure tier"
  type        = string
  default     = "standard"
}

variable "subnet_ids" {
  description = "Data subnet IDs for the RDS instance"
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs for the RDS instance"
  type        = list(string)
}

variable "database_name" {
  description = "Name of the default database"
  type        = string
  default     = "appdb"
}

# -----------------------------------------------------------------------------
# RDS PostgreSQL Instance
# -----------------------------------------------------------------------------

module "rds" {
  source  = "app.terraform.io/canani/module-rds-instance/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  subnet_ids         = var.subnet_ids
  security_group_ids = var.security_group_ids

  # Engine
  engine         = "postgres"
  engine_version = "16.4"

  # Database
  database_name   = var.database_name
  master_username = "admin"

  # Let RDS manage the master password via Secrets Manager
  manage_master_user_password = true

  # Encryption
  storage_encrypted = true

  # Backup
  backup_retention_period = 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "Mon:04:00-Mon:05:00"

  # Protection
  skip_final_snapshot = var.environment != "production"

  # Logs
  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  # Optional: override tier defaults
  # instance_class        = "db.t4g.medium"
  # allocated_storage     = 50
  # max_allocated_storage = 200
  # multi_az              = true

  tags = {
    Example = "rds-instance"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "rds_instance_id" {
  description = "RDS instance ID"
  value       = module.rds.id
}

output "rds_instance_arn" {
  description = "RDS instance ARN"
  value       = module.rds.arn
}

output "rds_instance_name" {
  description = "RDS instance identifier"
  value       = module.rds.name
}

output "rds_endpoint" {
  description = "RDS connection endpoint"
  value       = module.rds.config.endpoint
}

output "rds_address" {
  description = "RDS hostname"
  value       = module.rds.config.address
}

output "rds_port" {
  description = "RDS port"
  value       = module.rds.config.port
}

output "rds_database_name" {
  description = "Database name"
  value       = module.rds.config.database_name
}

output "rds_config" {
  description = "Resolved RDS configuration"
  value       = module.rds.config
}
