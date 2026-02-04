# =============================================================================
# CloudWatch Logs Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Log Groups
# -----------------------------------------------------------------------------

output "log_groups" {
  description = "Map of log group configurations"
  value = {
    for key, lg in aws_cloudwatch_log_group.this : key => {
      name              = lg.name
      arn               = lg.arn
      retention_in_days = lg.retention_in_days
    }
  }
}

output "log_group_names" {
  description = "Map of log group names"
  value       = { for key, lg in aws_cloudwatch_log_group.this : key => lg.name }
}

output "log_group_arns" {
  description = "Map of log group ARNs"
  value       = { for key, lg in aws_cloudwatch_log_group.this : key => lg.arn }
}

# -----------------------------------------------------------------------------
# Primary Log Group (first one)
# -----------------------------------------------------------------------------

output "id" {
  description = "Primary log group name"
  value       = length(aws_cloudwatch_log_group.this) > 0 ? values(aws_cloudwatch_log_group.this)[0].name : null
}

output "arn" {
  description = "Primary log group ARN"
  value       = length(aws_cloudwatch_log_group.this) > 0 ? values(aws_cloudwatch_log_group.this)[0].arn : null
}

output "name" {
  description = "Primary log group name"
  value       = length(aws_cloudwatch_log_group.this) > 0 ? values(aws_cloudwatch_log_group.this)[0].name : null
}

# -----------------------------------------------------------------------------
# Metric Filters
# -----------------------------------------------------------------------------

output "metric_filter_ids" {
  description = "Map of metric filter IDs"
  value       = { for key, mf in aws_cloudwatch_log_metric_filter.this : key => mf.id }
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration"
  value = {
    tier                      = var.tier
    default_retention_in_days = local.retention_in_days
    log_group_count           = length(aws_cloudwatch_log_group.this)
    metric_filter_count       = length(aws_cloudwatch_log_metric_filter.this)
    subscription_filter_count = length(aws_cloudwatch_log_subscription_filter.this)
    kms_encrypted             = var.kms_key_id != null
  }
}
