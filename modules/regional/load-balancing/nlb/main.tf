# =============================================================================
# NLB Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Network Load Balancer
# -----------------------------------------------------------------------------

resource "aws_lb" "this" {
  name               = local.nlb_name_truncated
  internal           = var.internal
  load_balancer_type = "network"
  subnets            = var.subnet_ids
  ip_address_type    = var.ip_address_type

  enable_cross_zone_load_balancing = local.enable_cross_zone_load_balancing
  enable_deletion_protection       = local.enable_deletion_protection

  dynamic "access_logs" {
    for_each = local.access_logs_enabled ? [1] : []
    content {
      bucket  = var.access_logs_bucket
      prefix  = var.access_logs_prefix != "" ? var.access_logs_prefix : local.name_prefix
      enabled = true
    }
  }

  tags = merge(local.tags, {
    Name = local.nlb_name
  })
}

# -----------------------------------------------------------------------------
# Target Groups
# -----------------------------------------------------------------------------

resource "aws_lb_target_group" "this" {
  for_each = var.target_groups

  name                 = substr("${local.name_prefix}-${each.key}", 0, min(32, length("${local.name_prefix}-${each.key}")))
  port                 = each.value.port
  protocol             = each.value.protocol
  target_type          = each.value.target_type
  vpc_id               = var.vpc_id
  deregistration_delay = each.value.deregistration_delay

  health_check {
    enabled             = each.value.health_check.enabled
    protocol            = each.value.health_check.protocol
    port                = each.value.health_check.port
    path                = each.value.health_check.protocol == "HTTP" || each.value.health_check.protocol == "HTTPS" ? each.value.health_check.path : null
    healthy_threshold   = each.value.health_check.healthy_threshold
    unhealthy_threshold = each.value.health_check.unhealthy_threshold
    interval            = each.value.health_check.interval
  }

  dynamic "stickiness" {
    for_each = each.value.stickiness != null ? [each.value.stickiness] : []
    content {
      enabled = stickiness.value.enabled
      type    = stickiness.value.type
    }
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-${each.key}-tg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Listeners
# -----------------------------------------------------------------------------

resource "aws_lb_listener" "this" {
  for_each = { for idx, l in var.listeners : "${l.protocol}-${l.port}" => l }

  load_balancer_arn = aws_lb.this.arn
  port              = each.value.port
  protocol          = each.value.protocol

  ssl_policy      = each.value.protocol == "TLS" ? coalesce(each.value.ssl_policy, "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09") : null
  certificate_arn = each.value.protocol == "TLS" ? each.value.certificate_arn : null

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[each.value.target_group_key].arn
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-${each.value.protocol}-${each.value.port}-listener"
  })
}
