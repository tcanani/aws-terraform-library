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
  deployment_type             = coalesce(var.deployment_type, local.is_server ? local.tier_config.deployment_type : "BLUE_GREEN")
  deployment_option           = coalesce(var.deployment_option, local.is_server ? local.tier_config.deployment_option : "WITH_TRAFFIC_CONTROL")
  minimum_healthy_hosts_type  = coalesce(var.minimum_healthy_hosts_type, local.tier_config.minimum_healthy_hosts_type)
  minimum_healthy_hosts_value = coalesce(var.minimum_healthy_hosts_value, local.tier_config.minimum_healthy_hosts_value)
  auto_rollback               = coalesce(var.auto_rollback, local.tier_config.auto_rollback)

  # Determine managed policy based on compute platform
  # ECS and Lambda deployments are always blue/green with traffic control.
  is_server = var.compute_platform == "Server"

  managed_policy_arn = {
    Server = "arn:aws:iam::aws:policy/service-role/AWSCodeDeployRole"
    ECS    = "arn:aws:iam::aws:policy/AWSCodeDeployRoleForECS"
    Lambda = "arn:aws:iam::aws:policy/service-role/AWSCodeDeployRoleForLambda"
  }[var.compute_platform]

  deployment_config_name = coalesce(var.deployment_config_name, {
    Server = "CodeDeployDefault.AllAtOnce"
    ECS    = "CodeDeployDefault.ECSAllAtOnce"
    Lambda = "CodeDeployDefault.LambdaAllAtOnce"
  }[var.compute_platform])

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
