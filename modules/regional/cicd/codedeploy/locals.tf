# =============================================================================
# CodeDeploy Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enabled                     = false
      deployment_type             = "IN_PLACE"
      deployment_option           = "WITHOUT_TRAFFIC_CONTROL"
      minimum_healthy_hosts_type  = "HOST_COUNT"
      minimum_healthy_hosts_value = 0
      auto_rollback               = false
    }
    starter = {
      enabled                     = true
      deployment_type             = "IN_PLACE"
      deployment_option           = "WITHOUT_TRAFFIC_CONTROL"
      minimum_healthy_hosts_type  = "HOST_COUNT"
      minimum_healthy_hosts_value = 0
      auto_rollback               = true
    }
    standard = {
      enabled                     = true
      deployment_type             = "BLUE_GREEN"
      deployment_option           = "WITH_TRAFFIC_CONTROL"
      minimum_healthy_hosts_type  = "FLEET_PERCENT"
      minimum_healthy_hosts_value = 50
      auto_rollback               = true
    }
    enterprise = {
      enabled                     = true
      deployment_type             = "BLUE_GREEN"
      deployment_option           = "WITH_TRAFFIC_CONTROL"
      minimum_healthy_hosts_type  = "FLEET_PERCENT"
      minimum_healthy_hosts_value = 75
      auto_rollback               = true
    }
  }

  defaults    = local.tier_defaults.starter
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enabled                     = coalesce(var.enabled, local.tier_config.enabled)
  deployment_type             = coalesce(var.deployment_type, local.tier_config.deployment_type)
  deployment_option           = coalesce(var.deployment_option, local.tier_config.deployment_option)
  minimum_healthy_hosts_type  = coalesce(var.minimum_healthy_hosts_type, local.tier_config.minimum_healthy_hosts_type)
  minimum_healthy_hosts_value = coalesce(var.minimum_healthy_hosts_value, local.tier_config.minimum_healthy_hosts_value)
  auto_rollback               = coalesce(var.auto_rollback, local.tier_config.auto_rollback)

  # Determine managed policy based on compute platform
  managed_policy_arn = var.compute_platform == "ECS" ? "arn:aws:iam::aws:policy/AWSCodeDeployRoleForECS" : "arn:aws:iam::aws:policy/AWSCodeDeployRole"

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix           = "${var.name}-${var.environment}"
  app_name              = "${local.name_prefix}-deploy"
  deployment_group_name = "${local.name_prefix}-dg"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "codedeploy"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
