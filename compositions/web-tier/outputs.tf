# =============================================================================
# Web Tier Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# ALB
# -----------------------------------------------------------------------------

output "alb_id" {
  description = "ALB ID"
  value       = module.alb.id
}

output "alb_arn" {
  description = "ALB ARN"
  value       = module.alb.arn
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.alb.dns_name
}

output "alb_zone_id" {
  description = "ALB Route 53 zone ID"
  value       = module.alb.zone_id
}

output "alb_arn_suffix" {
  description = "ALB ARN suffix (for CloudWatch)"
  value       = module.alb.arn_suffix
}

# -----------------------------------------------------------------------------
# Target Group
# -----------------------------------------------------------------------------

output "target_group_id" {
  description = "Target group ID"
  value       = module.target_group.id
}

output "target_group_arn" {
  description = "Target group ARN"
  value       = module.target_group.arn
}

output "target_group_arn_suffix" {
  description = "Target group ARN suffix (for CloudWatch)"
  value       = module.target_group.arn_suffix
}

# -----------------------------------------------------------------------------
# Auto Scaling Group
# -----------------------------------------------------------------------------

output "asg_id" {
  description = "Auto Scaling Group ID"
  value       = module.asg.id
}

output "asg_arn" {
  description = "Auto Scaling Group ARN"
  value       = module.asg.arn
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.asg.name
}

output "launch_template_id" {
  description = "Launch template ID"
  value       = module.asg.launch_template_id
}

# -----------------------------------------------------------------------------
# URLs
# -----------------------------------------------------------------------------

output "http_url" {
  description = "HTTP URL"
  value       = "http://${module.alb.dns_name}"
}

output "https_url" {
  description = "HTTPS URL (if certificate configured)"
  value       = var.certificate_arn != null ? "https://${module.alb.dns_name}" : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this web tier"
  value = {
    tier                = var.tier
    instance_type       = local.instance_type
    min_size            = local.min_size
    max_size            = local.max_size
    desired_capacity    = local.desired_capacity
    deletion_protection = local.deletion_protection
    https_enabled       = var.certificate_arn != null
    spot_enabled        = var.enable_spot_instances
    cpu_scaling_enabled = var.enable_cpu_scaling
  }
}
