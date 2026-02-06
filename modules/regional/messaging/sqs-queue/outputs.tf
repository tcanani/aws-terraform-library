# =============================================================================
# SQS Queue Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Main Queue
# -----------------------------------------------------------------------------

output "id" {
  description = "SQS queue ID (URL)"
  value       = aws_sqs_queue.this.id
}

output "arn" {
  description = "SQS queue ARN"
  value       = aws_sqs_queue.this.arn
}

output "name" {
  description = "SQS queue name"
  value       = aws_sqs_queue.this.name
}

output "url" {
  description = "SQS queue URL"
  value       = aws_sqs_queue.this.url
}

# -----------------------------------------------------------------------------
# Dead Letter Queue
# -----------------------------------------------------------------------------

output "dlq_id" {
  description = "Dead letter queue ID (URL)"
  value       = local.create_dlq ? aws_sqs_queue.dlq[0].id : null
}

output "dlq_arn" {
  description = "Dead letter queue ARN"
  value       = local.create_dlq ? aws_sqs_queue.dlq[0].arn : null
}

output "dlq_url" {
  description = "Dead letter queue URL"
  value       = local.create_dlq ? aws_sqs_queue.dlq[0].url : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this SQS queue"
  value = {
    tier                       = var.tier
    enable_encryption          = local.enable_encryption
    kms_master_key_id          = local.kms_master_key_id
    fifo_queue                 = var.fifo_queue
    message_retention_seconds  = local.message_retention_seconds
    visibility_timeout_seconds = local.visibility_timeout_seconds
    create_dlq                 = local.create_dlq
    max_receive_count          = local.max_receive_count
  }
}
