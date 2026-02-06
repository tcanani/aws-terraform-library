# =============================================================================
# NLB Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "NLB ID"
  value       = aws_lb.this.id
}

output "arn" {
  description = "NLB ARN"
  value       = aws_lb.this.arn
}

output "arn_suffix" {
  description = "NLB ARN suffix (for CloudWatch metrics)"
  value       = aws_lb.this.arn_suffix
}

output "name" {
  description = "NLB name"
  value       = aws_lb.this.name
}

# -----------------------------------------------------------------------------
# DNS
# -----------------------------------------------------------------------------

output "dns_name" {
  description = "NLB DNS name"
  value       = aws_lb.this.dns_name
}

output "zone_id" {
  description = "NLB Route53 zone ID"
  value       = aws_lb.this.zone_id
}

# -----------------------------------------------------------------------------
# Listeners
# -----------------------------------------------------------------------------

output "listener_arns" {
  description = "Map of listener keys to listener ARNs"
  value       = { for k, v in aws_lb_listener.this : k => v.arn }
}

# -----------------------------------------------------------------------------
# Target Groups
# -----------------------------------------------------------------------------

output "target_group_arns" {
  description = "Map of target group keys to target group ARNs"
  value       = { for k, v in aws_lb_target_group.this : k => v.arn }
}

output "target_group_arn_suffixes" {
  description = "Map of target group keys to ARN suffixes (for CloudWatch metrics)"
  value       = { for k, v in aws_lb_target_group.this : k => v.arn_suffix }
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this NLB"
  value = {
    tier                             = var.tier
    internal                         = var.internal
    enable_cross_zone_load_balancing = local.enable_cross_zone_load_balancing
    enable_deletion_protection       = local.enable_deletion_protection
    enable_access_logs               = local.access_logs_enabled
    dns_name                         = aws_lb.this.dns_name
    zone_id                          = aws_lb.this.zone_id
    listener_arns                    = { for k, v in aws_lb_listener.this : k => v.arn }
    target_group_arns                = { for k, v in aws_lb_target_group.this : k => v.arn }
  }
}

# -----------------------------------------------------------------------------
# For Target Registration
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID (passthrough for target registration)"
  value       = var.vpc_id
}
