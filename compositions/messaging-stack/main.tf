# =============================================================================
# Messaging Stack Composition - Main
# =============================================================================
# Combines: SNS Topic, SQS Queue, EventBridge
# =============================================================================

# -----------------------------------------------------------------------------
# SNS Topic
# -----------------------------------------------------------------------------

module "sns" {
  source  = "app.terraform.io/canani/module-sns-topic/aws"
  version = "~> 1.0"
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
  source  = "app.terraform.io/canani/module-sqs-queue/aws"
  version = "~> 1.0"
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
  source  = "app.terraform.io/canani/module-eventbridge/aws"
  version = "~> 1.0"
  count  = var.create_eventbridge ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  rules = var.eventbridge_rules

  tags = local.tags
}
