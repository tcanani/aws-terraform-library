# =============================================================================
# Target Group Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      health_check_interval = 30
      health_check_timeout  = 10
      healthy_threshold     = 2
      unhealthy_threshold   = 3
      deregistration_delay  = 30
    }
    starter = {
      health_check_interval = 30
      health_check_timeout  = 10
      healthy_threshold     = 2
      unhealthy_threshold   = 3
      deregistration_delay  = 30
    }
    standard = {
      health_check_interval = 15
      health_check_timeout  = 5
      healthy_threshold     = 2
      unhealthy_threshold   = 2
      deregistration_delay  = 60
    }
    enterprise = {
      health_check_interval = 10
      health_check_timeout  = 5
      healthy_threshold     = 2
      unhealthy_threshold   = 2
      deregistration_delay  = 120
    }
  }

  defaults = {
    health_check_interval = 30
    health_check_timeout  = 10
    healthy_threshold     = 2
    unhealthy_threshold   = 3
    deregistration_delay  = 30
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  health_check_interval = coalesce(var.health_check_interval, local.tier_config.health_check_interval)
  health_check_timeout  = coalesce(var.health_check_timeout, local.tier_config.health_check_timeout)
  healthy_threshold     = coalesce(var.healthy_threshold, local.tier_config.healthy_threshold)
  unhealthy_threshold   = coalesce(var.unhealthy_threshold, local.tier_config.unhealthy_threshold)
  deregistration_delay  = coalesce(var.deregistration_delay, local.tier_config.deregistration_delay)

  # Health check protocol defaults to target protocol
  health_check_protocol = coalesce(var.health_check_protocol, var.protocol)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  tg_name     = "${local.name_prefix}-tg"

  # AWS allows 32 characters and no hyphen at the end. The hash keeps two long
  # names that start alike from becoming the same.
  tg_name_short = length(local.tg_name) <= 32 ? local.tg_name : "${trimsuffix(substr(local.tg_name, 0, 27), "-")}-${substr(sha256(local.tg_name), 0, 4)}"

  # ---------------------------------------------------------------------------
  # Listener Rule
  # ---------------------------------------------------------------------------
  # Only use plan-time-known values for count/for_each conditions.
  # var.listener_rule_conditions is always a literal; var.listener_arn may be
  # a resource attribute unknown at plan time.
  create_listener_rule = var.listener_rule_conditions != null

  has_path_pattern = local.create_listener_rule && length(var.listener_rule_conditions.path_patterns) > 0
  has_host_header  = local.create_listener_rule && length(var.listener_rule_conditions.host_headers) > 0

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "target-group"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
