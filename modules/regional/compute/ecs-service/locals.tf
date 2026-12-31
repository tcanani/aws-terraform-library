# =============================================================================
# ECS Service Module - Locals (Tier Resolution)
# =============================================================================

data "aws_region" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      cpu                    = 256
      memory                 = 512
      desired_count          = 1
      enable_autoscaling     = false
      min_count              = 1
      max_count              = 1
      enable_circuit_breaker = false
    }
    starter = {
      cpu                    = 256
      memory                 = 512
      desired_count          = 1
      enable_autoscaling     = false
      min_count              = 1
      max_count              = 1
      enable_circuit_breaker = false
    }
    standard = {
      cpu                    = 512
      memory                 = 1024
      desired_count          = 2
      enable_autoscaling     = true
      min_count              = 2
      max_count              = 6
      enable_circuit_breaker = true
    }
    enterprise = {
      cpu                    = 1024
      memory                 = 2048
      desired_count          = 3
      enable_autoscaling     = true
      min_count              = 3
      max_count              = 10
      enable_circuit_breaker = true
    }
  }

  defaults = {
    cpu                    = 256
    memory                 = 512
    desired_count          = 1
    enable_autoscaling     = false
    min_count              = 1
    max_count              = 1
    enable_circuit_breaker = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  cpu                    = coalesce(var.cpu, local.tier_config.cpu)
  memory                 = coalesce(var.memory, local.tier_config.memory)
  desired_count          = coalesce(var.desired_count, local.tier_config.desired_count)
  enable_autoscaling     = coalesce(var.enable_autoscaling, local.tier_config.enable_autoscaling)
  min_count              = coalesce(var.min_count, local.tier_config.min_count)
  max_count              = coalesce(var.max_count, local.tier_config.max_count)
  enable_circuit_breaker = coalesce(var.enable_circuit_breaker, local.tier_config.enable_circuit_breaker)

  # ---------------------------------------------------------------------------
  # IAM
  # ---------------------------------------------------------------------------
  create_execution_role = var.task_execution_role_arn == null
  create_task_role      = var.task_role_arn == null

  task_execution_role_arn = local.create_execution_role ? aws_iam_role.execution[0].arn : var.task_execution_role_arn
  task_role_arn           = local.create_task_role ? aws_iam_role.task[0].arn : var.task_role_arn

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix    = "${var.name}-${var.environment}"
  service_name   = "${local.name_prefix}-service"
  log_group_name = "/ecs/${local.name_prefix}"

  # ---------------------------------------------------------------------------
  # Container Definition
  # ---------------------------------------------------------------------------
  container_name = var.name

  environment_variables = [
    for key, value in var.environment_variables : {
      name  = key
      value = value
    }
  ]

  secrets = [
    for key, value in var.secrets : {
      name      = key
      valueFrom = value
    }
  ]

  container_definitions = jsonencode([
    {
      name      = local.container_name
      image     = var.container_image
      cpu       = local.cpu
      memory    = local.memory
      essential = true

      portMappings = [
        {
          containerPort = var.container_port
          protocol      = "tcp"
        }
      ]

      environment = local.environment_variables
      secrets     = local.secrets

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = local.log_group_name
          "awslogs-region"        = data.aws_region.current.region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "ecs-service"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
