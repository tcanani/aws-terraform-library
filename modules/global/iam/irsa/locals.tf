# =============================================================================
# IRSA Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      max_session_duration  = 3600
      force_detach_policies = true
    }
    starter = {
      max_session_duration  = 3600
      force_detach_policies = true
    }
    standard = {
      max_session_duration  = 7200
      force_detach_policies = true
    }
    enterprise = {
      max_session_duration  = 43200
      force_detach_policies = false
    }
  }

  defaults = {
    max_session_duration  = 3600
    force_detach_policies = true
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  max_session_duration  = coalesce(var.max_session_duration, local.tier_config.max_session_duration)
  force_detach_policies = coalesce(var.force_detach_policies, local.tier_config.force_detach_policies)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  role_name   = "${local.name_prefix}-irsa-${var.service_account_namespace}-${var.service_account_name}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "irsa"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
