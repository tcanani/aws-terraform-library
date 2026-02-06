# =============================================================================
# ECS Cluster Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# ECS Cluster
# -----------------------------------------------------------------------------

resource "aws_ecs_cluster" "this" {
  name = local.cluster_name

  setting {
    name  = "containerInsights"
    value = local.container_insights ? "enabled" : "disabled"
  }

  dynamic "configuration" {
    for_each = local.enable_execute_command_logging ? [1] : []
    content {
      execute_command_configuration {
        logging = "OVERRIDE"

        log_configuration {
          cloud_watch_log_group_name = aws_cloudwatch_log_group.execute_command[0].name
        }
      }
    }
  }

  tags = merge(local.tags, {
    Name = local.cluster_name
  })
}

# -----------------------------------------------------------------------------
# Capacity Providers
# -----------------------------------------------------------------------------

resource "aws_ecs_cluster_capacity_providers" "this" {
  cluster_name       = aws_ecs_cluster.this.name
  capacity_providers = local.capacity_providers

  dynamic "default_capacity_provider_strategy" {
    for_each = [var.default_capacity_provider]
    content {
      capacity_provider = default_capacity_provider_strategy.value
      weight            = 1
      base              = 0
    }
  }
}

# -----------------------------------------------------------------------------
# Execute Command Log Group
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "execute_command" {
  count = local.enable_execute_command_logging ? 1 : 0

  name              = local.log_group_name
  retention_in_days = 90

  tags = merge(local.tags, {
    Name = local.log_group_name
  })
}
