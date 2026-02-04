# =============================================================================
# CloudTrail Module - Outputs
# =============================================================================

output "id" {
  description = "CloudTrail trail ID"
  value       = aws_cloudtrail.this.id
}

output "arn" {
  description = "CloudTrail trail ARN"
  value       = aws_cloudtrail.this.arn
}

output "name" {
  description = "CloudTrail trail name"
  value       = aws_cloudtrail.this.name
}

output "home_region" {
  description = "CloudTrail home region"
  value       = aws_cloudtrail.this.home_region
}

output "s3_bucket_name" {
  description = "S3 bucket name for CloudTrail logs"
  value       = var.create_s3_bucket ? aws_s3_bucket.cloudtrail[0].id : var.s3_bucket_name
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN for CloudTrail logs"
  value       = var.create_s3_bucket ? aws_s3_bucket.cloudtrail[0].arn : null
}

output "cloudwatch_log_group_name" {
  description = "CloudWatch log group name"
  value       = local.enable_cloudwatch_logs ? aws_cloudwatch_log_group.cloudtrail[0].name : null
}

output "cloudwatch_log_group_arn" {
  description = "CloudWatch log group ARN"
  value       = local.enable_cloudwatch_logs ? aws_cloudwatch_log_group.cloudtrail[0].arn : null
}

output "config" {
  description = "Resolved configuration for this CloudTrail"
  value = {
    tier                          = var.tier
    multi_region                  = local.is_multi_region
    organization_trail            = var.is_organization_trail
    cloudwatch_logs               = local.enable_cloudwatch_logs
    cloudwatch_log_retention_days = local.cloudwatch_log_retention_days
    log_retention_days            = local.log_retention_days
    s3_data_events                = local.enable_s3_data_events
    lambda_data_events            = local.enable_lambda_data_events
    insight_selectors             = local.enable_insight_selectors
    log_file_validation           = var.enable_log_file_validation
  }
}
