# =============================================================================
# CloudWatch Logs Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Log Groups
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "this" {
  for_each = local.log_groups

  name              = each.value.name
  retention_in_days = each.value.retention_in_days
  kms_key_id        = each.value.kms_key_id
  skip_destroy      = each.value.skip_destroy

  tags = merge(local.tags, each.value.tags, {
    Name = each.value.name
  })
}

# -----------------------------------------------------------------------------
# Metric Filters
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_metric_filter" "this" {
  for_each = var.metric_filters

  name           = "${var.name}-${var.environment}-${each.key}"
  pattern        = each.value.pattern
  log_group_name = aws_cloudwatch_log_group.this[each.value.log_group_key].name

  metric_transformation {
    namespace     = each.value.metric_namespace
    name          = each.value.metric_name
    value         = each.value.metric_value
    default_value = each.value.default_value
    dimensions    = each.value.dimensions
    unit          = each.value.unit
  }
}

# -----------------------------------------------------------------------------
# Subscription Filters
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_subscription_filter" "this" {
  for_each = var.subscription_filters

  name            = "${var.name}-${var.environment}-${each.key}"
  log_group_name  = aws_cloudwatch_log_group.this[each.value.log_group_key].name
  filter_pattern  = each.value.filter_pattern
  destination_arn = each.value.destination_arn
  role_arn        = each.value.role_arn
  distribution    = each.value.distribution
}
