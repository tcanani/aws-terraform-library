# =============================================================================
# Target Group Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Target Group
# -----------------------------------------------------------------------------

resource "aws_lb_target_group" "this" {
  name        = local.tg_name_truncated
  port        = var.target_type != "lambda" ? var.port : null
  protocol    = var.target_type != "lambda" ? var.protocol : null
  vpc_id      = var.target_type != "lambda" ? var.vpc_id : null
  target_type = var.target_type

  protocol_version     = var.target_type != "lambda" ? var.protocol_version : null
  deregistration_delay = var.target_type != "lambda" ? local.deregistration_delay : null
  slow_start           = var.target_type != "lambda" && var.slow_start > 0 ? var.slow_start : null

  load_balancing_algorithm_type = var.target_type == "instance" || var.target_type == "ip" ? var.load_balancing_algorithm : null

  health_check {
    enabled             = var.health_check_enabled
    path                = var.target_type != "lambda" ? var.health_check_path : null
    port                = var.target_type != "lambda" ? var.health_check_port : null
    protocol            = var.target_type != "lambda" ? local.health_check_protocol : null
    interval            = local.health_check_interval
    timeout             = var.target_type != "lambda" ? local.health_check_timeout : null
    healthy_threshold   = local.healthy_threshold
    unhealthy_threshold = local.unhealthy_threshold
    matcher             = var.target_type != "lambda" ? var.health_check_matcher : null
  }

  dynamic "stickiness" {
    for_each = var.stickiness_enabled && var.target_type != "lambda" ? [1] : []
    content {
      enabled         = true
      type            = var.stickiness_type
      cookie_duration = var.stickiness_type == "lb_cookie" ? var.stickiness_duration : null
      cookie_name     = var.stickiness_type == "app_cookie" ? var.stickiness_cookie_name : null
    }
  }

  tags = merge(local.tags, {
    Name = local.tg_name
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Listener Rule (optional)
# -----------------------------------------------------------------------------

resource "aws_lb_listener_rule" "this" {
  count = local.create_listener_rule ? 1 : 0

  listener_arn = var.listener_arn
  priority     = var.listener_rule_priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }

  # Path pattern condition
  dynamic "condition" {
    for_each = local.has_path_pattern ? [1] : []
    content {
      path_pattern {
        values = var.listener_rule_conditions.path_patterns
      }
    }
  }

  # Host header condition
  dynamic "condition" {
    for_each = local.has_host_header ? [1] : []
    content {
      host_header {
        values = var.listener_rule_conditions.host_headers
      }
    }
  }

  tags = local.tags
}
