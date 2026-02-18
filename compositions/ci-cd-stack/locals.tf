# =============================================================================
# CI/CD Stack Composition - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enabled         = false
      create_pipeline = false
      create_deploy   = false
    }
    starter = {
      enabled         = true
      create_pipeline = true
      create_deploy   = false
    }
    standard = {
      enabled         = true
      create_pipeline = true
      create_deploy   = true
    }
    enterprise = {
      enabled         = true
      create_pipeline = true
      create_deploy   = true
    }
  }

  defaults = local.tier_defaults.standard

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enabled         = coalesce(var.enabled, local.tier_config.enabled)
  create_pipeline = coalesce(var.create_pipeline, local.tier_config.create_pipeline)
  create_deploy   = coalesce(var.create_deploy, local.tier_config.create_deploy)

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "ci-cd-stack"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
