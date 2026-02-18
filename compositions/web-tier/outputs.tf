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
# Auto Scaling Group (when use_asg = true)
# -----------------------------------------------------------------------------

output "asg_id" {
  description = "Auto Scaling Group ID"
  value       = local.use_asg ? module.asg[0].id : null
}

output "asg_arn" {
  description = "Auto Scaling Group ARN"
  value       = local.use_asg ? module.asg[0].arn : null
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = local.use_asg ? module.asg[0].name : null
}

output "launch_template_id" {
  description = "Launch template ID"
  value       = local.use_asg ? module.asg[0].launch_template_id : null
}

# -----------------------------------------------------------------------------
# Standalone EC2 Instance (when use_asg = false)
# -----------------------------------------------------------------------------

output "ec2_instance_id" {
  description = "EC2 instance ID (when using standalone mode)"
  value       = local.use_asg ? null : module.ec2[0].id
}

output "ec2_public_ip" {
  description = "EC2 public IP / EIP (when using standalone mode)"
  value       = local.use_asg ? null : module.ec2[0].public_ip
}

output "ec2_private_ip" {
  description = "EC2 private IP (when using standalone mode)"
  value       = local.use_asg ? null : module.ec2[0].private_ip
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
    use_asg             = local.use_asg
    instance_type       = local.instance_type
    min_size            = local.use_asg ? local.min_size : null
    max_size            = local.use_asg ? local.max_size : null
    desired_capacity    = local.use_asg ? local.desired_capacity : null
    deletion_protection = local.deletion_protection
    https_enabled       = var.certificate_arn != null
    spot_enabled        = local.use_asg ? var.enable_spot_instances : false
    cpu_scaling_enabled = local.use_asg ? var.enable_cpu_scaling : false
  }
}
