# =============================================================================
# Container Tier Composition - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      desired_count      = 1
      enable_autoscaling = false
    }
    starter = {
      desired_count      = 1
      enable_autoscaling = false
    }
    standard = {
      desired_count      = 2
      enable_autoscaling = true
    }
    enterprise = {
      desired_count      = 3
      enable_autoscaling = true
    }
  }

  defaults = local.tier_defaults.standard

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  desired_count      = coalesce(var.desired_count, local.tier_config.desired_count)
  enable_autoscaling = coalesce(var.enable_autoscaling, local.tier_config.enable_autoscaling)

  endpoint_subnet_ids = coalesce(var.endpoint_subnet_ids, var.subnet_ids)

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "container-tier"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
