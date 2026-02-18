# =============================================================================
# SSO Permission Set Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      session_duration = "PT1H"
    }
    starter = {
      session_duration = "PT1H"
    }
    standard = {
      session_duration = "PT4H"
    }
    enterprise = {
      session_duration = "PT8H"
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  session_duration = coalesce(var.session_duration, local.tier_config.session_duration)

  description = coalesce(
    var.description,
    "SSO permission set for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Account Assignments Map
  # ---------------------------------------------------------------------------
  assignments_map = {
    for idx, assignment in var.account_assignments :
    "${assignment.account_id}-${assignment.principal_type}-${assignment.principal_id}" => assignment
  }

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
    Module      = "sso-permission-set"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
