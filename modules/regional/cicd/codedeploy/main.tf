# =============================================================================
# CodeDeploy Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role
# -----------------------------------------------------------------------------

resource "aws_iam_role" "codedeploy" {
  count = local.enabled ? 1 : 0

  name = "${local.name_prefix}-codedeploy-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "codedeploy.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-codedeploy-role"
  })
}

resource "aws_iam_role_policy_attachment" "codedeploy" {
  count = local.enabled ? 1 : 0

  role       = aws_iam_role.codedeploy[0].name
  policy_arn = local.managed_policy_arn
}

# -----------------------------------------------------------------------------
# CodeDeploy Application
# -----------------------------------------------------------------------------

resource "aws_codedeploy_app" "this" {
  count = local.enabled ? 1 : 0

  name             = local.app_name
  compute_platform = var.compute_platform

  tags = merge(local.tags, {
    Name = local.app_name
  })
}

# -----------------------------------------------------------------------------
# CodeDeploy Deployment Group
# -----------------------------------------------------------------------------

resource "aws_codedeploy_deployment_group" "this" {
  count = local.enabled ? 1 : 0

  app_name               = aws_codedeploy_app.this[0].name
  deployment_group_name  = local.deployment_group_name
  service_role_arn       = aws_iam_role.codedeploy[0].arn
  autoscaling_groups     = length(var.autoscaling_groups) > 0 ? var.autoscaling_groups : null
  deployment_config_name = local.deployment_config_name

  deployment_style {
    deployment_type   = local.deployment_type
    deployment_option = local.deployment_option
  }

  dynamic "ec2_tag_filter" {
    for_each = var.ec2_tag_filters
    content {
      key   = ec2_tag_filter.value.key
      type  = ec2_tag_filter.value.type
      value = ec2_tag_filter.value.value
    }
  }

  dynamic "ecs_service" {
    for_each = var.ecs_service != null ? [var.ecs_service] : []
    content {
      cluster_name = ecs_service.value.cluster_name
      service_name = ecs_service.value.service_name
    }
  }

  dynamic "blue_green_deployment_config" {
    for_each = local.deployment_type == "BLUE_GREEN" && var.compute_platform != "Lambda" ? [1] : []
    content {
      deployment_ready_option {
        action_on_timeout = "CONTINUE_DEPLOYMENT"
      }

      terminate_blue_instances_on_deployment_success {
        action                           = "TERMINATE"
        termination_wait_time_in_minutes = 5
      }

      dynamic "green_fleet_provisioning_option" {
        for_each = var.compute_platform == "Server" ? [1] : []
        content {
          action = length(var.autoscaling_groups) > 0 ? "COPY_AUTO_SCALING_GROUP" : "DISCOVER_EXISTING"
        }
      }
    }
  }

  dynamic "load_balancer_info" {
    for_each = var.target_group_name != null || var.target_group_pair != null ? [1] : []
    content {
      dynamic "target_group_info" {
        for_each = var.target_group_name != null && var.target_group_pair == null ? [1] : []
        content {
          name = var.target_group_name
        }
      }

      dynamic "target_group_pair_info" {
        for_each = var.target_group_pair != null ? [var.target_group_pair] : []
        content {
          prod_traffic_route {
            listener_arns = [target_group_pair_info.value.prod_listener_arn]
          }

          dynamic "test_traffic_route" {
            for_each = target_group_pair_info.value.test_listener_arn != null ? [1] : []
            content {
              listener_arns = [target_group_pair_info.value.test_listener_arn]
            }
          }

          target_group {
            name = target_group_pair_info.value.prod_target_group
          }

          target_group {
            name = target_group_pair_info.value.test_target_group
          }
        }
      }
    }
  }

  dynamic "auto_rollback_configuration" {
    for_each = local.auto_rollback ? [1] : []
    content {
      enabled = true
      events  = var.auto_rollback_events
    }
  }

  dynamic "trigger_configuration" {
    for_each = var.trigger_sns_topic_arn != null ? [1] : []
    content {
      trigger_events     = ["DeploymentFailure", "DeploymentSuccess", "DeploymentReady"]
      trigger_name       = "${local.name_prefix}-deployment-trigger"
      trigger_target_arn = var.trigger_sns_topic_arn
    }
  }

  dynamic "alarm_configuration" {
    for_each = var.alarm_configuration != null ? [var.alarm_configuration] : []
    content {
      alarms  = alarm_configuration.value.alarms
      enabled = alarm_configuration.value.enabled
    }
  }

  tags = merge(local.tags, {
    Name = local.deployment_group_name
  })
}
