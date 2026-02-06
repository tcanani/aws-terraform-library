# =============================================================================
# EventBridge Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Custom Event Bus
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_event_bus" "this" {
  count = local.create_custom_bus ? 1 : 0

  name = local.name_prefix

  tags = merge(local.tags, {
    Name = local.name_prefix
  })
}

# -----------------------------------------------------------------------------
# Event Rules
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_event_rule" "this" {
  for_each = var.rules

  name                = "${local.name_prefix}-${each.key}"
  description         = each.value.description
  event_bus_name      = local.create_custom_bus ? aws_cloudwatch_event_bus.this[0].name : "default"
  event_pattern       = each.value.event_pattern
  schedule_expression = each.value.schedule_expression
  state               = each.value.state

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-${each.key}"
  })
}

# -----------------------------------------------------------------------------
# Event Targets
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_event_target" "this" {
  for_each = local.rule_targets

  rule           = aws_cloudwatch_event_rule.this[each.value.rule_name].name
  event_bus_name = local.create_custom_bus ? aws_cloudwatch_event_bus.this[0].name : "default"
  arn            = each.value.target.arn
  input          = each.value.target.input
  input_path     = each.value.target.input_path
  role_arn       = each.value.target.role_arn
  target_id      = each.key
}

# -----------------------------------------------------------------------------
# Cross-Account Event Bus Policy
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "cross_account" {
  count = local.enable_cross_account ? 1 : 0

  statement {
    sid    = "AllowCrossAccountPutEvents"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [for id in var.cross_account_ids : "arn:aws:iam::${id}:root"]
    }

    actions   = ["events:PutEvents"]
    resources = [local.create_custom_bus ? aws_cloudwatch_event_bus.this[0].arn : "arn:aws:events:*:*:event-bus/default"]
  }
}

resource "aws_cloudwatch_event_bus_policy" "this" {
  count = local.enable_cross_account ? 1 : 0

  event_bus_name = aws_cloudwatch_event_bus.this[0].name
  policy         = data.aws_iam_policy_document.cross_account[0].json
}
