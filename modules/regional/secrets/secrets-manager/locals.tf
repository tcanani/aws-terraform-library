# =============================================================================
# Secrets Manager Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      recovery_window_in_days = 0
      rotation_enabled        = false
      rotation_days           = 30
      replica_regions         = []
    }
    starter = {
      recovery_window_in_days = 7
      rotation_enabled        = false
      rotation_days           = 30
      replica_regions         = []
    }
    standard = {
      recovery_window_in_days = 14
      rotation_enabled        = false
      rotation_days           = 30
      replica_regions         = []
    }
    enterprise = {
      recovery_window_in_days = 30
      rotation_enabled        = false # Requires Lambda ARN
      rotation_days           = 7
      replica_regions         = [] # Requires explicit regions
    }
  }

  defaults = {
    recovery_window_in_days = 7
    rotation_enabled        = false
    rotation_days           = 30
    replica_regions         = []
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  recovery_window_in_days = coalesce(var.recovery_window_in_days, local.tier_config.recovery_window_in_days)
  rotation_enabled        = coalesce(var.rotation_enabled, local.tier_config.rotation_enabled) && var.rotation_lambda_arn != null
  rotation_days           = coalesce(var.rotation_days, local.tier_config.rotation_days)
  replica_regions         = coalesce(var.replica_regions, local.tier_config.replica_regions)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  secret_name = var.secret_suffix != null ? "${var.name}/${var.environment}/${var.secret_suffix}" : "${var.name}/${var.environment}"

  # ---------------------------------------------------------------------------
  # Secret Value
  # ---------------------------------------------------------------------------
  # Priority: secret_string > secret_binary > generate_password
  has_secret_string = var.secret_string != null
  has_secret_binary = var.secret_binary != null
  needs_generation  = var.generate_password && !local.has_secret_string && !local.has_secret_binary

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "secrets-manager"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
