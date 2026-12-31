# =============================================================================
# EC2 ASG Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role & Instance Profile
# -----------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? 1 : 0

  name = "${local.name_prefix}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-ec2-role"
  })
}

# Attach SSM policy for Session Manager access
resource "aws_iam_role_policy_attachment" "ssm" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Attach CloudWatch agent policy
resource "aws_iam_role_policy_attachment" "cloudwatch" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# Attach custom policies
resource "aws_iam_role_policy_attachment" "custom" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? length(var.iam_role_policies) : 0

  role       = aws_iam_role.this[0].name
  policy_arn = var.iam_role_policies[count.index]
}

resource "aws_iam_instance_profile" "this" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? 1 : 0

  name = "${local.name_prefix}-ec2-profile"
  role = aws_iam_role.this[0].name

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-ec2-profile"
  })
}

# -----------------------------------------------------------------------------
# Launch Template
# -----------------------------------------------------------------------------

resource "aws_launch_template" "this" {
  name = local.lt_name

  image_id      = local.ami_id
  instance_type = local.instance_types[0] # Default instance type
  key_name      = var.key_name
  user_data     = local.user_data

  vpc_security_group_ids = var.security_group_ids

  iam_instance_profile {
    arn = var.iam_instance_profile_arn != null ? var.iam_instance_profile_arn : (
      var.create_iam_role ? aws_iam_instance_profile.this[0].arn : null
    )
  }

  monitoring {
    enabled = local.enable_detailed_monitoring
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = local.root_volume_size
      volume_type           = local.root_volume_type
      encrypted             = var.root_volume_encrypted
      kms_key_id            = var.root_volume_kms_key_id
      delete_on_termination = true
    }
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 required
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  tag_specifications {
    resource_type = "instance"
    tags          = merge(local.tags, var.instance_tags, { Name = "${local.name_prefix}-instance" })
  }

  tag_specifications {
    resource_type = "volume"
    tags          = merge(local.tags, { Name = "${local.name_prefix}-volume" })
  }

  tags = merge(local.tags, {
    Name = local.lt_name
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Auto Scaling Group
# -----------------------------------------------------------------------------

resource "aws_autoscaling_group" "this" {
  name                = local.asg_name
  vpc_zone_identifier = var.subnet_ids

  min_size         = local.min_size
  max_size         = local.max_size
  desired_capacity = local.desired_capacity

  health_check_type         = var.health_check_type
  health_check_grace_period = var.health_check_grace_period
  default_cooldown          = var.default_cooldown

  target_group_arns = var.target_group_arns
  enabled_metrics   = var.enabled_metrics

  wait_for_capacity_timeout = var.wait_for_capacity_timeout

  # Mixed instances policy (for multiple instance types or spot)
  dynamic "mixed_instances_policy" {
    for_each = local.use_mixed_instances ? [1] : []
    content {
      launch_template {
        launch_template_specification {
          launch_template_id = aws_launch_template.this.id
          version            = aws_launch_template.this.latest_version
        }

        dynamic "override" {
          for_each = local.launch_template_overrides
          content {
            instance_type = override.value.instance_type
          }
        }
      }

      instances_distribution {
        on_demand_base_capacity                  = local.enable_spot ? local.on_demand_base_capacity : null
        on_demand_percentage_above_base_capacity = local.enable_spot ? var.on_demand_percentage : 100
        spot_allocation_strategy                 = local.enable_spot ? var.spot_allocation_strategy : null
      }
    }
  }

  # Simple launch template (single instance type, no spot)
  dynamic "launch_template" {
    for_each = local.use_mixed_instances ? [] : [1]
    content {
      id      = aws_launch_template.this.id
      version = aws_launch_template.this.latest_version
    }
  }

  # Instance refresh for rolling updates
  dynamic "instance_refresh" {
    for_each = var.instance_refresh_enabled ? [1] : []
    content {
      strategy = "Rolling"
      preferences {
        min_healthy_percentage = var.instance_refresh_min_healthy
        instance_warmup        = var.instance_refresh_warmup
      }
    }
  }

  # Dynamic tags
  dynamic "tag" {
    for_each = local.asg_tags
    content {
      key                 = tag.value.key
      value               = tag.value.value
      propagate_at_launch = tag.value.propagate_at_launch
    }
  }

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [desired_capacity] # Allow external scaling
  }
}

# -----------------------------------------------------------------------------
# CPU Target Tracking Scaling Policy
# -----------------------------------------------------------------------------

resource "aws_autoscaling_policy" "cpu_target_tracking" {
  count = local.enable_cpu_scaling ? 1 : 0

  name                      = "${local.asg_name}-cpu-target-tracking"
  autoscaling_group_name    = aws_autoscaling_group.this.name
  policy_type               = "TargetTrackingScaling"
  estimated_instance_warmup = local.scale_out_cooldown

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value     = local.cpu_target_value
    disable_scale_in = false
  }
}
