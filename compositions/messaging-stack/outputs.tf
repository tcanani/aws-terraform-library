# =============================================================================
# Messaging Stack Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# SNS
# -----------------------------------------------------------------------------

output "sns_topic_arn" {
  description = "SNS topic ARN"
  value       = var.create_sns ? module.sns[0].arn : null
}

output "sns_topic_name" {
  description = "SNS topic name"
  value       = var.create_sns ? module.sns[0].name : null
}

# -----------------------------------------------------------------------------
# SQS
# -----------------------------------------------------------------------------

output "sqs_queue_url" {
  description = "SQS queue URL"
  value       = var.create_sqs ? module.sqs[0].url : null
}

output "sqs_queue_arn" {
  description = "SQS queue ARN"
  value       = var.create_sqs ? module.sqs[0].arn : null
}

output "sqs_dlq_url" {
  description = "SQS dead-letter queue URL"
  value       = var.create_sqs ? module.sqs[0].dlq_url : null
}

output "sqs_dlq_arn" {
  description = "SQS dead-letter queue ARN"
  value       = var.create_sqs ? module.sqs[0].dlq_arn : null
}

# -----------------------------------------------------------------------------
# EventBridge
# -----------------------------------------------------------------------------

output "eventbridge_bus_name" {
  description = "EventBridge event bus name"
  value       = var.create_eventbridge ? module.eventbridge[0].name : null
}

output "eventbridge_bus_arn" {
  description = "EventBridge event bus ARN"
  value       = var.create_eventbridge ? module.eventbridge[0].arn : null
}

output "eventbridge_rule_arns" {
  description = "Map of EventBridge rule names to ARNs"
  value       = var.create_eventbridge ? module.eventbridge[0].rule_arns : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this messaging stack"
  value = {
    tier                = var.tier
    sns_enabled         = var.create_sns
    sqs_enabled         = var.create_sqs
    eventbridge_enabled = var.create_eventbridge
    sns_sqs_wired       = local.create_sns_sqs_subscription
    sns_config          = var.create_sns ? module.sns[0].config : null
    sqs_config          = var.create_sqs ? module.sqs[0].config : null
    eventbridge_config  = var.create_eventbridge ? module.eventbridge[0].config : null
  }
}
