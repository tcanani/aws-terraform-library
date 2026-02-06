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
