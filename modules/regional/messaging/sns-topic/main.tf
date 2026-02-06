# =============================================================================
# SNS Topic Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# SNS Topic
# -----------------------------------------------------------------------------

resource "aws_sns_topic" "this" {
  name = local.topic_name

  display_name                = var.display_name
  fifo_topic                  = var.fifo_topic
  content_based_deduplication = var.fifo_topic ? var.content_based_deduplication : null
  kms_master_key_id           = local.kms_master_key_id
  delivery_policy             = var.delivery_policy

  tags = merge(local.tags, {
    Name = local.topic_name
  })
}

# -----------------------------------------------------------------------------
# Topic Policy
# -----------------------------------------------------------------------------

resource "aws_sns_topic_policy" "this" {
  count = var.policy != null ? 1 : 0

  arn    = aws_sns_topic.this.arn
  policy = var.policy
}

# -----------------------------------------------------------------------------
# Subscriptions
# -----------------------------------------------------------------------------

resource "aws_sns_topic_subscription" "this" {
  for_each = { for idx, sub in var.subscriptions : "${sub.protocol}-${idx}" => sub }

  topic_arn            = aws_sns_topic.this.arn
  protocol             = each.value.protocol
  endpoint             = each.value.endpoint
  filter_policy        = each.value.filter_policy
  raw_message_delivery = each.value.raw_message_delivery
}
