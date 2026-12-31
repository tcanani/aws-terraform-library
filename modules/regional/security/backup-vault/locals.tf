# =============================================================================
# Backup Vault Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      use_custom_kms      = false
      enable_vault_lock   = false
      min_retention_days  = 1
      max_retention_days  = 7
      changeable_for_days = null
    }
    starter = {
      use_custom_kms      = false
      enable_vault_lock   = false
      min_retention_days  = 1
      max_retention_days  = 30
      changeable_for_days = null
    }
    standard = {
      use_custom_kms      = true
      enable_vault_lock   = false
      min_retention_days  = 1
      max_retention_days  = 365
      changeable_for_days = null
    }
    enterprise = {
      use_custom_kms      = true
      enable_vault_lock   = true
      min_retention_days  = 7
      max_retention_days  = 1825
      changeable_for_days = null # governance mode; setting it makes the lock permanent
    }
  }

  defaults = {
    use_custom_kms      = false
    enable_vault_lock   = false
    min_retention_days  = 1
    max_retention_days  = 30
    changeable_for_days = null
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  use_custom_kms      = coalesce(var.use_custom_kms, local.tier_config.use_custom_kms)
  enable_vault_lock   = coalesce(var.enable_vault_lock, local.tier_config.enable_vault_lock)
  min_retention_days  = var.min_retention_days != null ? var.min_retention_days : local.tier_config.min_retention_days
  max_retention_days  = var.max_retention_days != null ? var.max_retention_days : local.tier_config.max_retention_days
  changeable_for_days = var.changeable_for_days != null ? var.changeable_for_days : local.tier_config.changeable_for_days

  # Only use KMS key if custom KMS is enabled and a key ARN is provided
  effective_kms_key_arn = local.use_custom_kms ? var.kms_key_arn : null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  vault_name  = "${local.name_prefix}-backup-vault"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "backup-vault"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
