# =============================================================================
# EFS Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      performance_mode                       = "generalPurpose"
      throughput_mode                        = "bursting"
      enable_backup                          = false
      lifecycle_policy_transition_to_ia      = null
      lifecycle_policy_transition_to_primary = null
    }
    starter = {
      performance_mode                       = "generalPurpose"
      throughput_mode                        = "bursting"
      enable_backup                          = false
      lifecycle_policy_transition_to_ia      = null
      lifecycle_policy_transition_to_primary = null
    }
    standard = {
      performance_mode                       = "generalPurpose"
      throughput_mode                        = "elastic"
      enable_backup                          = true
      lifecycle_policy_transition_to_ia      = null
      lifecycle_policy_transition_to_primary = null
    }
    enterprise = {
      performance_mode                       = "generalPurpose"
      throughput_mode                        = "elastic"
      enable_backup                          = true
      lifecycle_policy_transition_to_ia      = "AFTER_30_DAYS"
      lifecycle_policy_transition_to_primary = "AFTER_1_ACCESS"
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  performance_mode                       = coalesce(var.performance_mode, local.tier_config.performance_mode)
  throughput_mode                        = coalesce(var.throughput_mode, local.tier_config.throughput_mode)
  enable_backup                          = coalesce(var.enable_backup, local.tier_config.enable_backup)
  lifecycle_policy_transition_to_ia      = var.lifecycle_policy_transition_to_ia != null ? var.lifecycle_policy_transition_to_ia : local.tier_config.lifecycle_policy_transition_to_ia
  lifecycle_policy_transition_to_primary = var.lifecycle_policy_transition_to_primary != null ? var.lifecycle_policy_transition_to_primary : local.tier_config.lifecycle_policy_transition_to_primary

  # KMS key: use provided key or null (AWS managed)
  kms_key_id = var.encrypted ? var.kms_key_id : null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "efs"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
