# =============================================================================
# Terraform Backend Module - Locals (Tier Resolution)
# =============================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      encryption_type                    = "SSE-S3"
      enable_access_logging              = false
      noncurrent_version_expiration_days = 0
      enable_dynamodb_pitr               = false
      enable_deletion_protection         = false
    }
    starter = {
      encryption_type                    = "SSE-S3"
      enable_access_logging              = false
      noncurrent_version_expiration_days = 0
      enable_dynamodb_pitr               = false
      enable_deletion_protection         = false
    }
    standard = {
      encryption_type                    = "SSE-KMS-MANAGED"
      enable_access_logging              = false
      noncurrent_version_expiration_days = 90
      enable_dynamodb_pitr               = false
      enable_deletion_protection         = true
    }
    enterprise = {
      encryption_type                    = "SSE-KMS-CMK"
      enable_access_logging              = true
      noncurrent_version_expiration_days = 365
      enable_dynamodb_pitr               = true
      enable_deletion_protection         = true
    }
  }

  defaults    = local.tier_defaults.starter
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  encryption_type                    = coalesce(var.encryption_type, local.tier_config.encryption_type)
  enable_access_logging              = coalesce(var.enable_access_logging, local.tier_config.enable_access_logging)
  noncurrent_version_expiration_days = coalesce(var.noncurrent_version_expiration_days, local.tier_config.noncurrent_version_expiration_days)
  enable_dynamodb_pitr               = coalesce(var.enable_dynamodb_pitr, local.tier_config.enable_dynamodb_pitr)
  enable_deletion_protection         = coalesce(var.enable_deletion_protection, local.tier_config.enable_deletion_protection)

  # ---------------------------------------------------------------------------
  # Encryption
  # ---------------------------------------------------------------------------
  use_kms_managed = local.encryption_type == "SSE-KMS-MANAGED"
  use_kms_cmk     = local.encryption_type == "SSE-KMS-CMK"
  use_kms         = local.use_kms_managed || local.use_kms_cmk
  kms_key_id      = local.use_kms_cmk ? aws_kms_key.this[0].arn : null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  account_id    = data.aws_caller_identity.current.account_id
  region        = data.aws_region.current.region
  name_prefix   = "${var.name}-${var.environment}"
  bucket_name   = coalesce(var.bucket_name, "${local.name_prefix}-terraform-state-${local.account_id}")
  dynamodb_name = coalesce(var.dynamodb_table_name, "${local.name_prefix}-terraform-locks")

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "terraform-backend"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
