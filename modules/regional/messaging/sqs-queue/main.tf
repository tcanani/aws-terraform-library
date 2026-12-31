# =============================================================================
# SQS Queue Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Main Queue
# -----------------------------------------------------------------------------

resource "aws_sqs_queue" "this" {
  name = local.queue_name

  fifo_queue                  = var.fifo_queue
  content_based_deduplication = var.fifo_queue ? var.content_based_deduplication : null
  delay_seconds               = var.delay_seconds
  max_message_size            = var.max_message_size
  message_retention_seconds   = local.message_retention_seconds
  receive_wait_time_seconds   = var.receive_wait_time_seconds
  visibility_timeout_seconds  = local.visibility_timeout_seconds
  kms_master_key_id           = local.kms_master_key_id

  tags = merge(local.tags, {
    Name = local.queue_name
  })
}

# -----------------------------------------------------------------------------
# Dead Letter Queue
# -----------------------------------------------------------------------------

resource "aws_sqs_queue" "dlq" {
  count = local.create_dlq ? 1 : 0

  name = local.dlq_name

  fifo_queue                = var.fifo_queue
  message_retention_seconds = var.dlq_message_retention_seconds
  kms_master_key_id         = local.kms_master_key_id

  tags = merge(local.tags, {
    Name = local.dlq_name
    Role = "dead-letter-queue"
  })
}

# -----------------------------------------------------------------------------
# Redrive Policy (Main Queue -> DLQ)
# -----------------------------------------------------------------------------

resource "aws_sqs_queue_redrive_policy" "this" {
  count = local.create_dlq ? 1 : 0

  queue_url = aws_sqs_queue.this.url

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[0].arn
    maxReceiveCount     = local.max_receive_count
  })
}

# -----------------------------------------------------------------------------
# Redrive Allow Policy (DLQ allows Main Queue)
# -----------------------------------------------------------------------------

resource "aws_sqs_queue_redrive_allow_policy" "dlq" {
  count = local.create_dlq ? 1 : 0

  queue_url = aws_sqs_queue.dlq[0].url

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.this.arn]
  })
}

# -----------------------------------------------------------------------------
# Queue Policy
# -----------------------------------------------------------------------------

resource "aws_sqs_queue_policy" "this" {
  count = var.policy != null ? 1 : 0

  queue_url = aws_sqs_queue.this.url
  policy    = var.policy
}

# -----------------------------------------------------------------------------
# KMS Key
# -----------------------------------------------------------------------------

# The AWS managed key does not let other AWS services use it, so messages from
# them never arrive at an encrypted queue. This key allows the services in
# kms_service_principals, and any principal of this account that goes through
# SQS, as the AWS managed key does.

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

  description             = "SQS queue ${local.queue_name}"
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
          Sid       = "AccountUseThroughSQS"
          Effect    = "Allow"
          Principal = { AWS = "*" }
          Action    = ["kms:Decrypt", "kms:GenerateDataKey*", "kms:DescribeKey"]
          Resource  = "*"
          Condition = {
            StringEquals = {
              "kms:CallerAccount" = data.aws_caller_identity.current[0].account_id
              "kms:ViaService"    = "sqs.${data.aws_region.current[0].region}.amazonaws.com"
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
    Name = "${local.name_prefix}-sqs"
  })
}
