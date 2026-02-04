# =============================================================================
# Target Group Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Target group ID"
  value       = aws_lb_target_group.this.id
}

output "arn" {
  description = "Target group ARN"
  value       = aws_lb_target_group.this.arn
}

output "arn_suffix" {
  description = "Target group ARN suffix (for CloudWatch metrics)"
  value       = aws_lb_target_group.this.arn_suffix
}

output "name" {
  description = "Target group name"
  value       = aws_lb_target_group.this.name
}

# -----------------------------------------------------------------------------
# Target Group Details
# -----------------------------------------------------------------------------

output "port" {
  description = "Target group port"
  value       = aws_lb_target_group.this.port
}

output "protocol" {
  description = "Target group protocol"
  value       = aws_lb_target_group.this.protocol
}

output "target_type" {
  description = "Target type"
  value       = aws_lb_target_group.this.target_type
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_lb_target_group.this.vpc_id
}

# -----------------------------------------------------------------------------
# Listener Rule
# -----------------------------------------------------------------------------

output "listener_rule_arn" {
  description = "Listener rule ARN (if created)"
  value       = local.create_listener_rule ? aws_lb_listener_rule.this[0].arn : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this target group"
  value = {
    tier                  = var.tier
    port                  = var.port
    protocol              = var.protocol
    target_type           = var.target_type
    health_check_interval = local.health_check_interval
    health_check_path     = var.health_check_path
    healthy_threshold     = local.healthy_threshold
    unhealthy_threshold   = local.unhealthy_threshold
    deregistration_delay  = local.deregistration_delay
    stickiness_enabled    = var.stickiness_enabled
  }
}

# -----------------------------------------------------------------------------
# For CloudWatch Alarms
# -----------------------------------------------------------------------------

output "load_balancer_arns" {
  description = "List of ALB ARNs associated with this target group"
  value       = aws_lb_target_group.this.load_balancer_arns
}
