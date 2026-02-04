# =============================================================================
# Route 53 Failover Module - Main
# =============================================================================

# -----------------------------------------------------------------------------
# Hosted Zone
# -----------------------------------------------------------------------------

resource "aws_route53_zone" "this" {
  count = var.create_hosted_zone ? 1 : 0

  name = var.domain_name

  tags = merge(local.tags, {
    Name = var.domain_name
  })
}

# -----------------------------------------------------------------------------
# Health Check - Primary
# -----------------------------------------------------------------------------

resource "aws_route53_health_check" "primary" {
  fqdn              = var.primary_alb_dns_name
  port              = var.health_check_port
  type              = var.health_check_type
  resource_path     = var.health_check_type != "TCP" ? var.health_check_path : null
  request_interval  = local.health_check_interval
  failure_threshold = local.health_check_failure_threshold
  measure_latency   = true
  enable_sni        = var.health_check_type == "HTTPS"

  tags = merge(local.tags, {
    Name = "${var.name}-${var.environment}-primary-hc"
  })
}

# -----------------------------------------------------------------------------
# Health Check - Secondary
# -----------------------------------------------------------------------------

resource "aws_route53_health_check" "secondary" {
  fqdn              = var.secondary_alb_dns_name
  port              = var.health_check_port
  type              = var.health_check_type
  resource_path     = var.health_check_type != "TCP" ? var.health_check_path : null
  request_interval  = local.health_check_interval
  failure_threshold = local.health_check_failure_threshold
  measure_latency   = true
  enable_sni        = var.health_check_type == "HTTPS"

  tags = merge(local.tags, {
    Name = "${var.name}-${var.environment}-secondary-hc"
  })
}

# -----------------------------------------------------------------------------
# Failover Records - Primary
# -----------------------------------------------------------------------------

resource "aws_route53_record" "primary" {
  zone_id = local.zone_id
  name    = var.primary_record_name
  type    = "A"

  failover_routing_policy {
    type = "PRIMARY"
  }

  set_identifier  = "primary"
  health_check_id = aws_route53_health_check.primary.id

  alias {
    name                   = var.primary_alb_dns_name
    zone_id                = var.primary_alb_zone_id
    evaluate_target_health = true
  }
}

# -----------------------------------------------------------------------------
# Failover Records - Secondary
# -----------------------------------------------------------------------------

resource "aws_route53_record" "secondary" {
  zone_id = local.zone_id
  name    = var.primary_record_name
  type    = "A"

  failover_routing_policy {
    type = "SECONDARY"
  }

  set_identifier  = "secondary"
  health_check_id = aws_route53_health_check.secondary.id

  alias {
    name                   = var.secondary_alb_dns_name
    zone_id                = var.secondary_alb_zone_id
    evaluate_target_health = true
  }
}

# -----------------------------------------------------------------------------
# Additional Failover Records
# -----------------------------------------------------------------------------

resource "aws_route53_health_check" "additional_primary" {
  for_each = var.additional_failover_records

  fqdn              = each.value.primary_alb_dns_name
  port              = var.health_check_port
  type              = var.health_check_type
  resource_path     = var.health_check_type != "TCP" ? each.value.health_check_path : null
  request_interval  = local.health_check_interval
  failure_threshold = local.health_check_failure_threshold
  measure_latency   = true
  enable_sni        = var.health_check_type == "HTTPS"

  tags = merge(local.tags, {
    Name = "${var.name}-${var.environment}-${each.key}-primary-hc"
  })
}

resource "aws_route53_record" "additional_primary" {
  for_each = var.additional_failover_records

  zone_id = local.zone_id
  name    = each.value.record_name
  type    = "A"

  failover_routing_policy {
    type = "PRIMARY"
  }

  set_identifier  = "${each.key}-primary"
  health_check_id = aws_route53_health_check.additional_primary[each.key].id

  alias {
    name                   = each.value.primary_alb_dns_name
    zone_id                = each.value.primary_alb_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "additional_secondary" {
  for_each = var.additional_failover_records

  zone_id = local.zone_id
  name    = each.value.record_name
  type    = "A"

  failover_routing_policy {
    type = "SECONDARY"
  }

  set_identifier = "${each.key}-secondary"

  alias {
    name                   = each.value.secondary_alb_dns_name
    zone_id                = each.value.secondary_alb_zone_id
    evaluate_target_health = true
  }
}

# -----------------------------------------------------------------------------
# CloudWatch Alarm for Health Check (Primary)
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "primary_health" {
  count = var.enable_health_check_notification && var.health_check_sns_topic_arn != null ? 1 : 0

  # Health check alarms must be in us-east-1
  alarm_name        = "${var.name}-${var.environment}-primary-health"
  alarm_description = "Primary region health check failed for ${var.primary_record_name}"

  namespace           = "AWS/Route53"
  metric_name         = "HealthCheckStatus"
  statistic           = "Minimum"
  comparison_operator = "LessThanThreshold"
  threshold           = 1
  evaluation_periods  = 1
  period              = 60

  dimensions = {
    HealthCheckId = aws_route53_health_check.primary.id
  }

  alarm_actions = [var.health_check_sns_topic_arn]
  ok_actions    = [var.health_check_sns_topic_arn]

  tags = local.tags
}
