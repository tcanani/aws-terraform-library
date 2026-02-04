# =============================================================================
# ALB Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Application Load Balancer
# -----------------------------------------------------------------------------

resource "aws_lb" "this" {
  name               = local.alb_name_truncated
  internal           = var.internal
  load_balancer_type = "application"
  security_groups    = var.security_group_ids
  subnets            = var.subnet_ids

  idle_timeout                     = local.idle_timeout
  enable_deletion_protection       = local.enable_deletion_protection
  enable_http2                     = var.enable_http2
  ip_address_type                  = var.ip_address_type
  drop_invalid_header_fields       = var.drop_invalid_header_fields
  preserve_host_header             = var.preserve_host_header
  enable_cross_zone_load_balancing = true

  dynamic "access_logs" {
    for_each = local.access_logs_enabled ? [1] : []
    content {
      bucket  = var.access_logs_bucket
      prefix  = var.access_logs_prefix != null ? var.access_logs_prefix : local.name_prefix
      enabled = true
    }
  }

  tags = merge(local.tags, {
    Name = local.alb_name
  })
}

# -----------------------------------------------------------------------------
# HTTPS Listener
# -----------------------------------------------------------------------------

resource "aws_lb_listener" "https" {
  count = local.create_https_listener ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = local.ssl_policy
  certificate_arn   = var.certificate_arn

  dynamic "default_action" {
    for_each = var.default_action_type == "forward" && var.default_target_group_arn != null ? [1] : []
    content {
      type             = "forward"
      target_group_arn = var.default_target_group_arn
    }
  }

  dynamic "default_action" {
    for_each = var.default_action_type == "fixed-response" || var.default_target_group_arn == null ? [1] : []
    content {
      type = "fixed-response"
      fixed_response {
        content_type = var.fixed_response_content_type
        message_body = var.fixed_response_message
        status_code  = var.fixed_response_status_code
      }
    }
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-https-listener"
  })
}

# -----------------------------------------------------------------------------
# HTTP Listener (redirect to HTTPS or default action)
# -----------------------------------------------------------------------------

resource "aws_lb_listener" "http" {
  count = local.create_http_listener ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  # Redirect to HTTPS if enabled
  dynamic "default_action" {
    for_each = local.http_redirect_to_https ? [1] : []
    content {
      type = "redirect"
      redirect {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }

  # Forward to target group if not redirecting
  dynamic "default_action" {
    for_each = !local.http_redirect_to_https && var.default_action_type == "forward" && var.default_target_group_arn != null ? [1] : []
    content {
      type             = "forward"
      target_group_arn = var.default_target_group_arn
    }
  }

  # Fixed response if not redirecting and no target group
  dynamic "default_action" {
    for_each = !local.http_redirect_to_https && (var.default_action_type == "fixed-response" || var.default_target_group_arn == null) ? [1] : []
    content {
      type = "fixed-response"
      fixed_response {
        content_type = var.fixed_response_content_type
        message_body = var.fixed_response_message
        status_code  = var.fixed_response_status_code
      }
    }
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-http-listener"
  })
}
