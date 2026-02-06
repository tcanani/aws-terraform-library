# =============================================================================
# SNS Topic Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Topic
# -----------------------------------------------------------------------------

output "id" {
  description = "SNS topic ID"
  value       = aws_sns_topic.this.id
}

output "arn" {
  description = "SNS topic ARN"
  value       = aws_sns_topic.this.arn
}

output "name" {
  description = "SNS topic name"
  value       = aws_sns_topic.this.name
}

# -----------------------------------------------------------------------------
# Subscriptions
# -----------------------------------------------------------------------------

output "subscriptions" {
  description = "Map of subscription protocol-index to ARN"
  value       = { for key, sub in aws_sns_topic_subscription.this : key => sub.arn }
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this SNS topic"
  value = {
    tier                        = var.tier
    enable_encryption           = local.enable_encryption
    kms_master_key_id           = local.kms_master_key_id
    fifo_topic                  = var.fifo_topic
    content_based_deduplication = var.content_based_deduplication
    subscription_count          = length(var.subscriptions)
  }
}
