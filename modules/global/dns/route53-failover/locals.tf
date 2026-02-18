# =============================================================================
# Route 53 Failover Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      health_check_interval          = 30
      health_check_failure_threshold = 3
    }
    starter = {
      health_check_interval          = 30
      health_check_failure_threshold = 3
    }
    standard = {
      health_check_interval          = 30
      health_check_failure_threshold = 3
    }
    enterprise = {
      health_check_interval          = 10
      health_check_failure_threshold = 2
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  health_check_interval          = coalesce(var.health_check_interval, local.tier_config.health_check_interval)
  health_check_failure_threshold = coalesce(var.health_check_failure_threshold, local.tier_config.health_check_failure_threshold)

  zone_id = var.create_hosted_zone ? aws_route53_zone.this[0].zone_id : var.hosted_zone_id

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "route53-failover"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
