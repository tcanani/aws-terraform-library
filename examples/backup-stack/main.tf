# =============================================================================
# Backup Stack Composition
# =============================================================================
# Sets up AWS Backup with a vault, plan, and tag-based resource selections.
# Backs up resources tagged with Backup=true on a daily schedule.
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

# -----------------------------------------------------------------------------
# Backup Stack Composition
# -----------------------------------------------------------------------------

module "backup" {
  source  = "app.terraform.io/canani/composition-backup-stack/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # Tag-based resource selection
  selections = [
    {
      name = "tagged-resources"
      selection_tags = [
        {
          type  = "STRINGEQUALS"
          key   = "Backup"
          value = "true"
        }
      ]
    },
    {
      name = "databases"
      selection_tags = [
        {
          type  = "STRINGEQUALS"
          key   = "Component"
          value = "database"
        }
      ]
    }
  ]

  # Optional: Override schedule and retention
  # schedule          = "cron(0 3 * * ? *)"  # Daily at 3 AM UTC
  # delete_after_days = 35

  # Optional: Enable cross-region backup
  # enable_cross_region   = true
  # destination_region    = "us-west-2"
  # destination_vault_arn = "arn:aws:backup:us-west-2:123456789012:backup-vault:..."

  # Optional: Vault lock for immutable backups
  # vault_lock_enabled = true

  tags = {
    Example = "backup-stack"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "vault_arn" {
  description = "Backup vault ARN"
  value       = module.backup.vault_arn
}

output "vault_name" {
  description = "Backup vault name"
  value       = module.backup.vault_name
}

output "plan_id" {
  description = "Backup plan ID"
  value       = module.backup.plan_id
}

output "plan_iam_role_arn" {
  description = "IAM role ARN used for backup operations"
  value       = module.backup.plan_iam_role_arn
}

output "config" {
  description = "Resolved backup stack configuration"
  value       = module.backup.config
}
