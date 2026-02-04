# =============================================================================
# CloudWatch Dashboard Module - Outputs
# =============================================================================

output "id" {
  description = "Dashboard name"
  value       = aws_cloudwatch_dashboard.this.dashboard_name
}

output "arn" {
  description = "Dashboard ARN"
  value       = aws_cloudwatch_dashboard.this.dashboard_arn
}

output "name" {
  description = "Dashboard name"
  value       = aws_cloudwatch_dashboard.this.dashboard_name
}

output "dashboard_name" {
  description = "Dashboard name (alias)"
  value       = aws_cloudwatch_dashboard.this.dashboard_name
}

output "dashboard_arn" {
  description = "Dashboard ARN (alias)"
  value       = aws_cloudwatch_dashboard.this.dashboard_arn
}

output "url" {
  description = "Dashboard URL in AWS Console"
  value       = "https://${local.region}.console.aws.amazon.com/cloudwatch/home?region=${local.region}#dashboards:name=${aws_cloudwatch_dashboard.this.dashboard_name}"
}

output "config" {
  description = "Resolved configuration summary"
  value = {
    tier                = var.tier
    widget_count        = length(local.all_widgets)
    alb_enabled         = var.alb_config.enabled
    ec2_enabled         = var.ec2_config.enabled
    rds_enabled         = var.rds_config.enabled
    elasticache_enabled = var.elasticache_config.enabled
    custom_widget_count = length(var.custom_widgets)
  }
}
