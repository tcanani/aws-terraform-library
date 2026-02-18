# =============================================================================
# Account Baseline Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      password_min_length       = 8
      password_max_age          = 0 # Never expires
      password_reuse_prevention = 0
      enforce_imdsv2            = false
    }
    starter = {
      password_min_length       = 14
      password_max_age          = 0 # Never expires
      password_reuse_prevention = 5
      enforce_imdsv2            = true
    }
    standard = {
      password_min_length       = 14
      password_max_age          = 90
      password_reuse_prevention = 12
      enforce_imdsv2            = true
    }
    enterprise = {
      password_min_length       = 16
      password_max_age          = 60
      password_reuse_prevention = 24
      enforce_imdsv2            = true
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  password_min_length       = coalesce(var.password_min_length, local.tier_config.password_min_length)
  password_max_age          = coalesce(var.password_max_age, local.tier_config.password_max_age)
  password_reuse_prevention = coalesce(var.password_reuse_prevention, local.tier_config.password_reuse_prevention)
  enforce_imdsv2            = coalesce(var.enforce_imdsv2, local.tier_config.enforce_imdsv2)

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "account-baseline"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
