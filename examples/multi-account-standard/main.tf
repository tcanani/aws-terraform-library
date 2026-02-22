# =============================================================================
# Multi-Account Foundation - Standard Tier
# =============================================================================
# Sets up an AWS Organization with multiple accounts, security baseline,
# GuardDuty, and CloudTrail. Ideal for companies that need account separation.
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
  description = "Organization name"
  type        = string
  default     = "acme"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "production"
}

# -----------------------------------------------------------------------------
# Multi-Account Foundation Blueprint
# -----------------------------------------------------------------------------

module "foundation" {
  source  = "app.terraform.io/canani/blueprint-multi-account-foundation/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = "standard"

  # Organization accounts
  # Note: ou_name must match the OU keys defined by the tier.
  # Standard tier creates: security, shared, workloads
  accounts = {
    security = {
      email   = "aws-security@acme.com"
      ou_name = "security"
    }
    shared = {
      email   = "aws-shared@acme.com"
      ou_name = "shared"
    }
    workload-dev = {
      email   = "aws-dev@acme.com"
      ou_name = "workloads"
    }
    workload-prod = {
      email   = "aws-prod@acme.com"
      ou_name = "workloads"
    }
  }

  # Optional: Enable SSO
  # enable_sso       = true
  # sso_instance_arn = "arn:aws:sso:::instance/ssoins-0123456789abcdef"
  # sso_permission_sets = {
  #   admin = {
  #     description         = "Full administrator access"
  #     session_duration    = "PT4H"
  #     managed_policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]
  #   }
  #   readonly = {
  #     description         = "Read-only access"
  #     session_duration    = "PT8H"
  #     managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
  #   }
  # }

  # Optional: Enable Security Hub aggregation
  # enable_security_hub_aggregation = true
  # security_hub_admin_account_id   = "123456789012"

  tags = {
    Example = "multi-account-standard"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "organization_id" {
  description = "Organization ID"
  value       = module.foundation.organization_id
}

output "master_account_id" {
  description = "Master account ID"
  value       = module.foundation.master_account_id
}

output "organizational_unit_ids" {
  description = "Map of OU names to their IDs"
  value       = module.foundation.organizational_unit_ids
}

output "account_ids" {
  description = "Map of account names to their IDs"
  value       = module.foundation.account_ids
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = module.foundation.guardduty_detector_id
}

output "cloudtrail_arn" {
  description = "CloudTrail trail ARN"
  value       = module.foundation.cloudtrail_arn
}

output "config" {
  description = "Resolved configuration summary"
  value       = module.foundation.config
}
