# =============================================================================
# ECS Cluster Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      container_insights             = false
      capacity_providers             = ["FARGATE"]
      enable_execute_command_logging = false
    }
    starter = {
      container_insights             = false
      capacity_providers             = ["FARGATE"]
      enable_execute_command_logging = false
    }
    standard = {
      container_insights             = true
      capacity_providers             = ["FARGATE", "FARGATE_SPOT"]
      enable_execute_command_logging = false
    }
    enterprise = {
      container_insights             = true
      capacity_providers             = ["FARGATE", "FARGATE_SPOT"]
      enable_execute_command_logging = true
    }
  }

  defaults = {
    container_insights             = false
    capacity_providers             = ["FARGATE"]
    enable_execute_command_logging = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  container_insights             = coalesce(var.container_insights, local.tier_config.container_insights)
  capacity_providers             = coalesce(var.capacity_providers, local.tier_config.capacity_providers)
  enable_execute_command_logging = coalesce(var.enable_execute_command_logging, local.tier_config.enable_execute_command_logging)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix    = "${var.name}-${var.environment}"
  cluster_name   = "${local.name_prefix}-cluster"
  log_group_name = coalesce(var.log_group_name, "/ecs/${local.name_prefix}/execute-command")

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "ecs-cluster"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
