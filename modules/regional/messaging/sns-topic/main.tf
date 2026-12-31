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

# -----------------------------------------------------------------------------
# KMS Key
# -----------------------------------------------------------------------------

# The AWS managed key does not let other AWS services use it, so messages from
# them never arrive at an encrypted topic. This key allows the services in
# kms_service_principals, and any principal of this account that goes through
# SNS, as the AWS managed key does.

data "aws_caller_identity" "current" {
  count = local.create_kms_key ? 1 : 0
}

data "aws_partition" "current" {
  count = local.create_kms_key ? 1 : 0
}

data "aws_region" "current" {
  count = local.create_kms_key ? 1 : 0
}

resource "aws_kms_key" "this" {
  count = local.create_kms_key ? 1 : 0

  description             = "SNS topic ${local.topic_name}"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Sid       = "AccountAdministration"
          Effect    = "Allow"
          Principal = { AWS = "arn:${data.aws_partition.current[0].partition}:iam::${data.aws_caller_identity.current[0].account_id}:root" }
          Action    = "kms:*"
          Resource  = "*"
        },
        {
          Sid       = "AccountUseThroughSNS"
          Effect    = "Allow"
          Principal = { AWS = "*" }
          Action    = ["kms:Decrypt", "kms:GenerateDataKey*", "kms:DescribeKey"]
          Resource  = "*"
          Condition = {
            StringEquals = {
              "kms:CallerAccount" = data.aws_caller_identity.current[0].account_id
              "kms:ViaService"    = "sns.${data.aws_region.current[0].region}.amazonaws.com"
            }
          }
        }
      ],
      length(var.kms_service_principals) > 0 ? [
        {
          Sid       = "ServicesSendMessages"
          Effect    = "Allow"
          Principal = { Service = var.kms_service_principals }
          Action    = ["kms:Decrypt", "kms:GenerateDataKey*"]
          Resource  = "*"
        }
      ] : []
    )
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-sns"
  })
}
