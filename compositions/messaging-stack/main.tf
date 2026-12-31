# =============================================================================
# Messaging Stack Composition - Main
# =============================================================================
# Combines: SNS Topic, SQS Queue, EventBridge
# =============================================================================

# -----------------------------------------------------------------------------
# SNS Topic
# -----------------------------------------------------------------------------

module "sns" {
  source = "../../modules/regional/messaging/sns-topic"
  count  = var.create_sns ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  create_kms_key = true

  subscriptions = local.sns_all_subscriptions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# SQS Queue
# -----------------------------------------------------------------------------

module "sqs" {
  source = "../../modules/regional/messaging/sqs-queue"
  count  = var.create_sqs ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  create_kms_key = true

  create_dlq = var.enable_dlq

  # Allow SNS to send messages to SQS
  policy = local.create_sns_sqs_subscription ? jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowSNSSendMessage"
        Effect    = "Allow"
        Principal = { Service = "sns.amazonaws.com" }
        Action    = "sqs:SendMessage"
        Resource  = module.sqs[0].arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = module.sns[0].arn
          }
        }
      }
    ]
  }) : null

  tags = local.tags
}

# -----------------------------------------------------------------------------
# EventBridge
# -----------------------------------------------------------------------------

module "eventbridge" {
  source = "../../modules/regional/messaging/eventbridge"
  count  = var.create_eventbridge ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  rules = var.eventbridge_rules

  tags = local.tags
}
