# =============================================================================
# Security Baseline Composition
# =============================================================================
# Enables GuardDuty, CloudTrail, Security Hub, and AWS Config rules.
# Provides comprehensive security monitoring for a single AWS account.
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
  default     = "mycompany"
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

variable "cloudtrail_s3_bucket_name" {
  description = "Existing S3 bucket for CloudTrail logs (creates new if not provided)"
  type        = string
  default     = null
}

variable "config_s3_bucket_name" {
  description = "S3 bucket name for AWS Config delivery channel"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Security Baseline Composition
# -----------------------------------------------------------------------------

module "security" {
  source  = "app.terraform.io/canani/composition-security-baseline/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # Account baseline (alias, EBS encryption, S3 block, IMDSv2)
  account_alias = "${var.name}-${var.environment}"

  # GuardDuty threat detection
  create_guardduty = true

  # CloudTrail audit logging
  create_cloudtrail         = true
  cloudtrail_s3_bucket_name = var.cloudtrail_s3_bucket_name

  # Security Hub
  enable_security_hub = true

  # AWS Config rules
  enable_config_rules   = true
  config_s3_bucket_name = var.config_s3_bucket_name

  # Optional: Custom Config rules
  # config_managed_rules = [
  #   {
  #     name              = "s3-bucket-versioning-enabled"
  #     source_identifier = "S3_BUCKET_VERSIONING_ENABLED"
  #   },
  #   {
  #     name              = "rds-instance-public-access-check"
  #     source_identifier = "RDS_INSTANCE_PUBLIC_ACCESS_CHECK"
  #   }
  # ]

  # Optional: KMS encryption for CloudTrail
  # cloudtrail_kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/..."
  # ebs_kms_key_id        = "arn:aws:kms:us-east-1:123456789012:key/..."

  # Optional: Security notifications
  # sns_topic_arn = "arn:aws:sns:us-east-1:123456789012:security-alerts"

  tags = {
    Example = "security-baseline"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "account_alias" {
  description = "AWS account alias"
  value       = module.security.account_alias
}

output "ebs_encryption_enabled" {
  description = "Whether default EBS encryption is enabled"
  value       = module.security.ebs_encryption_enabled
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = module.security.guardduty_detector_id
}

output "cloudtrail_arn" {
  description = "CloudTrail trail ARN"
  value       = module.security.cloudtrail_arn
}

output "cloudtrail_s3_bucket_name" {
  description = "CloudTrail S3 bucket name"
  value       = module.security.cloudtrail_s3_bucket_name
}

output "security_hub_arn" {
  description = "Security Hub ARN"
  value       = module.security.security_hub_arn
}

output "config_rules_id" {
  description = "Config recorder ID"
  value       = module.security.config_rules_id
}

output "config" {
  description = "Resolved security baseline configuration"
  value       = module.security.config
}
