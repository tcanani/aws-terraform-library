# =============================================================================
# EKS Fargate Profile Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enabled = false
    }
    starter = {
      enabled = false
    }
    standard = {
      enabled = false
    }
    enterprise = {
      enabled = true
    }
  }

  defaults = {
    enabled = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enabled      = coalesce(var.enabled, local.tier_config.enabled)
  profile_name = coalesce(var.profile_name, "${local.name_prefix}-fargate")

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
    Module      = "eks-fargate-profile"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
