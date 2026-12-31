# =============================================================================
# EventBridge Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      create_custom_bus    = false
      enable_cross_account = false
    }
    starter = {
      create_custom_bus    = false
      enable_cross_account = false
    }
    standard = {
      create_custom_bus    = true
      enable_cross_account = false
    }
    enterprise = {
      create_custom_bus    = true
      enable_cross_account = true
    }
  }

  defaults = {
    create_custom_bus    = false
    enable_cross_account = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  create_custom_bus    = coalesce(var.create_custom_bus, local.tier_config.create_custom_bus)
  enable_cross_account = coalesce(var.enable_cross_account, local.tier_config.enable_cross_account) && local.create_custom_bus && length(var.cross_account_ids) > 0

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix    = "${var.name}-${var.environment}"
  event_bus_name = local.create_custom_bus ? local.name_prefix : "default"

  # EventBridge only runs scheduled rules on the default bus, so they go there
  # even when a custom bus is created for the event patterns.
  rule_bus_names = {
    for rule_name, rule in var.rules : rule_name => (
      local.create_custom_bus && rule.schedule_expression == null ? aws_cloudwatch_event_bus.this[0].name : "default"
    )
  }

  # ---------------------------------------------------------------------------
  # Flatten rules -> targets for for_each
  # ---------------------------------------------------------------------------
  rule_targets = merge([
    for rule_name, rule in var.rules : {
      for idx, target in rule.targets :
      "${rule_name}-${idx}" => {
        rule_name = rule_name
        target    = target
      }
    }
  ]...)

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "eventbridge"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
