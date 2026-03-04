# =============================================================================
# Enterprise Platform — Master Account (Management)
# =============================================================================
# This is the AWS Organizations management account. It controls:
#   - Organization structure (OUs, accounts, SCPs)
#   - Account-level security baseline
#   - Organization-wide CloudTrail
#   - Security Hub aggregation
#
# DEPLOY ORDER: 1/3 — Deploy this first, then shared-account, then app-account.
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

variable "shared_account_email" {
  description = "Email for the shared services account"
  type        = string
}

variable "app_account_email" {
  description = "Email for the application account"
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
    Account     = "master"
    Example     = "enterprise-platform"
  }
}

# =============================================================================
# 1. AWS ORGANIZATIONS — OUs, Accounts, SCPs
# =============================================================================

module "organization" {
  source  = "app.terraform.io/canani/module-organization/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  organizational_units = {
    security  = {}
    shared    = {}
    workloads = {}
    sandbox   = {}
    suspended = {}
  }

  accounts = {
    shared = {
      email   = var.shared_account_email
      ou_name = "shared"
    }
    app = {
      email   = var.app_account_email
      ou_name = "workloads"
    }
  }

  create_deny_leave_org_scp   = true
  create_deny_root_access_scp = true

  tags = local.tags
}

# =============================================================================
# 2. ACCOUNT BASELINE — Master account hardening
# =============================================================================

module "account_baseline" {
  source  = "app.terraform.io/canani/module-account-baseline/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  account_alias = "${var.name}-master"

  tags = local.tags
}

# =============================================================================
# 3. CLOUDTRAIL — Organization-wide audit trail
# =============================================================================

module "cloudtrail" {
  source  = "app.terraform.io/canani/module-cloudtrail/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  is_organization_trail         = true
  is_multi_region               = true
  create_s3_bucket              = true
  enable_log_file_validation    = true
  include_global_service_events = true
  enable_cloudwatch_logs        = true
  enable_s3_data_events         = true
  enable_lambda_data_events     = true

  tags = local.tags
}

# =============================================================================
# 4. SECURITY HUB — Cross-account findings aggregation
# =============================================================================

module "security_hub" {
  source  = "app.terraform.io/canani/module-security-hub/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  enable_finding_aggregator = true
  aggregator_linking_mode   = "ALL_REGIONS"

  enable_organization_admin = true
  admin_account_id          = module.organization.account_ids["shared"]
  auto_enable_new_accounts  = true

  tags = local.tags
}

# =============================================================================
# OUTPUTS
# =============================================================================

output "organization_id" {
  description = "AWS Organization ID"
  value       = module.organization.id
}

output "organization_root_id" {
  description = "Organization root ID"
  value       = module.organization.root_id
}

output "shared_account_id" {
  description = "Shared services account ID — use in shared-account provider"
  value       = module.organization.account_ids["shared"]
}

output "app_account_id" {
  description = "Application account ID — use in app-account provider"
  value       = module.organization.account_ids["app"]
}

output "cloudtrail_arn" {
  description = "Organization CloudTrail ARN"
  value       = module.cloudtrail.arn
}

output "security_hub_arn" {
  description = "Security Hub ARN"
  value       = module.security_hub.arn
}
