# =============================================================================
# SSM Parameter Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      type       = "String"
      ssm_tier   = "Standard"
      kms_key_id = null
    }
    starter = {
      type       = "String"
      ssm_tier   = "Standard"
      kms_key_id = null
    }
    standard = {
      type       = "SecureString"
      ssm_tier   = "Advanced"
      kms_key_id = null # Uses default AWS-managed SSM KMS key
    }
    enterprise = {
      type       = "SecureString"
      ssm_tier   = "Advanced"
      kms_key_id = null # Expects customer-managed KMS key via variable
    }
  }

  defaults = {
    type       = "String"
    ssm_tier   = "Standard"
    kms_key_id = null
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  type     = coalesce(var.type, local.tier_config.type)
  ssm_tier = coalesce(var.ssm_tier, local.tier_config.ssm_tier)

  # KMS: use provided key, or tier default (null = AWS-managed or no encryption)
  # For SecureString without explicit kms_key_id, AWS uses the default aws/ssm key
  kms_key_id = var.kms_key_id != null ? var.kms_key_id : local.tier_config.kms_key_id

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  description = coalesce(
    var.description,
    "SSM parameter ${var.parameter_name} for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "ssm-parameter"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
