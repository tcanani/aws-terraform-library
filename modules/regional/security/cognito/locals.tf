# =============================================================================
# Cognito Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      mfa_configuration          = "OFF"
      password_min_length        = 8
      password_require_uppercase = false
      password_require_lowercase = true
      password_require_numbers   = true
      password_require_symbols   = false
      advanced_security_mode     = "OFF"
    }
    starter = {
      mfa_configuration          = "OPTIONAL"
      password_min_length        = 8
      password_require_uppercase = true
      password_require_lowercase = true
      password_require_numbers   = true
      password_require_symbols   = false
      advanced_security_mode     = "OFF"
    }
    standard = {
      mfa_configuration          = "OPTIONAL"
      password_min_length        = 12
      password_require_uppercase = true
      password_require_lowercase = true
      password_require_numbers   = true
      password_require_symbols   = true
      advanced_security_mode     = "AUDIT"
    }
    enterprise = {
      mfa_configuration          = "ON"
      password_min_length        = 12
      password_require_uppercase = true
      password_require_lowercase = true
      password_require_numbers   = true
      password_require_symbols   = true
      advanced_security_mode     = "ENFORCED"
    }
  }

  defaults = {
    mfa_configuration          = "OFF"
    password_min_length        = 8
    password_require_uppercase = true
    password_require_lowercase = true
    password_require_numbers   = true
    password_require_symbols   = false
    advanced_security_mode     = "OFF"
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  mfa_configuration          = coalesce(var.mfa_configuration, local.tier_config.mfa_configuration)
  password_min_length        = coalesce(var.password_min_length, local.tier_config.password_min_length)
  password_require_uppercase = coalesce(var.password_require_uppercase, local.tier_config.password_require_uppercase)
  password_require_lowercase = coalesce(var.password_require_lowercase, local.tier_config.password_require_lowercase)
  password_require_numbers   = coalesce(var.password_require_numbers, local.tier_config.password_require_numbers)
  password_require_symbols   = coalesce(var.password_require_symbols, local.tier_config.password_require_symbols)
  advanced_security_mode     = coalesce(var.advanced_security_mode, local.tier_config.advanced_security_mode)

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
    Module      = "cognito"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
