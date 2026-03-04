# =============================================================================
# Enterprise Platform — Shared Account
# =============================================================================
# Centralized networking and disaster recovery services shared across accounts:
#   - VPC for shared services (bastion, monitoring, etc.)
#   - Transit Gateway — hub for cross-account/cross-VPC routing (RAM shared)
#   - Centralized Backup vault — receives cross-account backup copies
#   - KMS keys for backup encryption
#
# DEPLOY ORDER: 2/3 — After master-account, before app-account.
#
# Outputs from this account feed into app-account variables:
#   transit_gateway_id       → app-account var.transit_gateway_id
#   backup_vault_arn         → app-account var.backup_destination_vault_arn
#   kms_backup_key_arn       → app-account var.shared_backup_kms_key_arn
#
# NOT IN LIBRARY (use native resources if needed):
#   - Client VPN (aws_ec2_client_vpn_endpoint)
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
  default     = "enterprise"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "production"
}

variable "app_account_id" {
  description = "Application account ID (for RAM sharing and backup policies)"
  type        = string
}

# -----------------------------------------------------------------------------
# Locals
# -----------------------------------------------------------------------------

locals {
  tier = "enterprise"

  tags = {
    Project     = var.name
    Environment = var.environment
    Account     = "shared"
    Example     = "enterprise-platform"
  }
}

# =============================================================================
# 1. ACCOUNT BASELINE — Shared account hardening
# =============================================================================

module "account_baseline" {
  source  = "app.terraform.io/canani/module-account-baseline/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  account_alias = "${var.name}-shared"

  tags = local.tags
}

# =============================================================================
# 2. NETWORK — Shared services VPC
# =============================================================================

module "vpc" {
  source  = "app.terraform.io/canani/module-vpc/aws"
  version = "~> 1.0"

  name        = "${var.name}-shared"
  environment = var.environment
  tier        = local.tier

  cidr_block       = "10.100.0.0/16"
  az_count         = 3
  enable_flow_logs = true

  tags = local.tags
}

module "nat" {
  source  = "app.terraform.io/canani/module-nat/aws"
  version = "~> 1.0"

  name        = "${var.name}-shared"
  environment = var.environment
  tier        = local.tier

  vpc_id                  = module.vpc.id
  public_subnet_ids       = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.config.private_route_table_ids

  tags = local.tags
}

module "sg_bastion" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"

  name        = "${var.name}-bastion"
  environment = var.environment
  tier        = local.tier
  vpc_id      = module.vpc.id
  type        = "bastion"

  tags = local.tags
}

# =============================================================================
# 3. TRANSIT GATEWAY — Cross-account hub (RAM shared to app account)
# =============================================================================

module "transit_gateway" {
  source  = "app.terraform.io/canani/module-transit-gateway/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  vpc_attachments = {
    shared = {
      vpc_id     = module.vpc.id
      subnet_ids = module.vpc.private_subnet_ids
    }
  }

  enable_ram_sharing = true
  ram_principals     = [var.app_account_id]

  tags = local.tags
}

# =============================================================================
# 4. ENCRYPTION — KMS keys for backup and general use
# =============================================================================

module "kms_backup" {
  source  = "app.terraform.io/canani/module-kms/aws"
  version = "~> 1.0"

  name        = "${var.name}-backup"
  environment = var.environment
  tier        = local.tier
  description = "KMS key for centralized backup vault encryption"

  tags = local.tags
}

module "kms_general" {
  source  = "app.terraform.io/canani/module-kms/aws"
  version = "~> 1.0"

  name        = "${var.name}-shared"
  environment = var.environment
  tier        = local.tier
  description = "KMS key for shared account resources"

  tags = local.tags
}

# =============================================================================
# 5. BACKUP — Centralized vault (receives cross-account copies)
# =============================================================================

module "backup_vault" {
  source  = "app.terraform.io/canani/module-backup-vault/aws"
  version = "~> 1.0"

  name        = "${var.name}-central"
  environment = var.environment
  tier        = local.tier

  kms_key_arn        = module.kms_backup.arn
  enable_vault_lock  = true
  min_retention_days = 30
  max_retention_days = 365

  tags = local.tags
}

module "backup_plan" {
  source  = "app.terraform.io/canani/module-backup-plan/aws"
  version = "~> 1.0"

  name        = "${var.name}-shared"
  environment = var.environment
  tier        = local.tier

  vault_name = module.backup_vault.name

  selections = [
    {
      name = "shared-resources"
      selection_tags = [
        {
          type  = "STRINGEQUALS"
          key   = "Backup"
          value = "true"
        }
      ]
    }
  ]

  tags = local.tags
}

# =============================================================================
# OUTPUTS — Feed these into app-account variables
# =============================================================================

output "vpc_id" {
  description = "Shared services VPC ID"
  value       = module.vpc.id
}

output "transit_gateway_id" {
  description = "Transit Gateway ID — pass to app-account var.transit_gateway_id"
  value       = module.transit_gateway.id
}

output "transit_gateway_arn" {
  description = "Transit Gateway ARN"
  value       = module.transit_gateway.arn
}

output "backup_vault_arn" {
  description = "Centralized backup vault ARN — pass to app-account var.backup_destination_vault_arn"
  value       = module.backup_vault.arn
}

output "kms_backup_key_arn" {
  description = "Backup KMS key ARN — pass to app-account var.shared_backup_kms_key_arn"
  value       = module.kms_backup.arn
}
