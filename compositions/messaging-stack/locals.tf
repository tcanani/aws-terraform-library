# =============================================================================
# Messaging Stack Composition - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "messaging-stack"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # ---------------------------------------------------------------------------
  # SNS -> SQS Subscription
  # ---------------------------------------------------------------------------
  create_sns_sqs_subscription = var.create_sns && var.create_sqs && var.sqs_subscribe_to_sns

  # Build SNS subscriptions list including SQS auto-subscription
  sns_all_subscriptions = concat(
    var.sns_subscriptions,
    local.create_sns_sqs_subscription ? [
      {
        protocol             = "sqs"
        endpoint             = module.sqs[0].arn
        filter_policy        = null
        raw_message_delivery = true
      }
    ] : []
  )
}
