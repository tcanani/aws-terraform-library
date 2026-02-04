# =============================================================================
# ALB Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "ALB ID"
  value       = aws_lb.this.id
}

output "arn" {
  description = "ALB ARN"
  value       = aws_lb.this.arn
}

output "arn_suffix" {
  description = "ALB ARN suffix (for CloudWatch metrics)"
  value       = aws_lb.this.arn_suffix
}

output "name" {
  description = "ALB name"
  value       = aws_lb.this.name
}

# -----------------------------------------------------------------------------
# DNS
# -----------------------------------------------------------------------------

output "dns_name" {
  description = "ALB DNS name"
  value       = aws_lb.this.dns_name
}

output "zone_id" {
  description = "ALB Route53 zone ID"
  value       = aws_lb.this.zone_id
}

# -----------------------------------------------------------------------------
# Listeners
# -----------------------------------------------------------------------------

output "https_listener_arn" {
  description = "HTTPS listener ARN"
  value       = local.create_https_listener ? aws_lb_listener.https[0].arn : null
}

output "http_listener_arn" {
  description = "HTTP listener ARN"
  value       = local.create_http_listener ? aws_lb_listener.http[0].arn : null
}

output "listener_arns" {
  description = "Map of listener ARNs"
  value = {
    https = local.create_https_listener ? aws_lb_listener.https[0].arn : null
    http  = local.create_http_listener ? aws_lb_listener.http[0].arn : null
  }
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this ALB"
  value = {
    tier                       = var.tier
    internal                   = var.internal
    idle_timeout               = local.idle_timeout
    enable_deletion_protection = local.enable_deletion_protection
    ssl_policy                 = local.ssl_policy
    enable_access_logs         = local.access_logs_enabled
    https_enabled              = local.create_https_listener
    http_enabled               = local.create_http_listener
    http_to_https_redirect     = local.http_redirect_to_https
  }
}

# -----------------------------------------------------------------------------
# For Target Group Association
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID (passthrough for target group creation)"
  value       = var.vpc_id
}

output "security_group_ids" {
  description = "Security group IDs (passthrough)"
  value       = var.security_group_ids
}
