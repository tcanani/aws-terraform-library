# =============================================================================
# EC2 ASG Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Auto Scaling Group
# -----------------------------------------------------------------------------

output "id" {
  description = "Auto Scaling Group ID"
  value       = aws_autoscaling_group.this.id
}

output "arn" {
  description = "Auto Scaling Group ARN"
  value       = aws_autoscaling_group.this.arn
}

output "name" {
  description = "Auto Scaling Group name"
  value       = aws_autoscaling_group.this.name
}

output "min_size" {
  description = "Minimum size of the ASG"
  value       = aws_autoscaling_group.this.min_size
}

output "max_size" {
  description = "Maximum size of the ASG"
  value       = aws_autoscaling_group.this.max_size
}

output "desired_capacity" {
  description = "Desired capacity of the ASG"
  value       = aws_autoscaling_group.this.desired_capacity
}

# -----------------------------------------------------------------------------
# Launch Template
# -----------------------------------------------------------------------------

output "launch_template_id" {
  description = "Launch Template ID"
  value       = aws_launch_template.this.id
}

output "launch_template_arn" {
  description = "Launch Template ARN"
  value       = aws_launch_template.this.arn
}

output "launch_template_latest_version" {
  description = "Launch Template latest version"
  value       = aws_launch_template.this.latest_version
}

# -----------------------------------------------------------------------------
# IAM
# -----------------------------------------------------------------------------

output "iam_role_arn" {
  description = "IAM role ARN (if created)"
  value       = var.create_iam_role && var.iam_instance_profile_arn == null ? aws_iam_role.this[0].arn : null
}

output "iam_role_name" {
  description = "IAM role name (if created)"
  value       = var.create_iam_role && var.iam_instance_profile_arn == null ? aws_iam_role.this[0].name : null
}

output "iam_instance_profile_arn" {
  description = "IAM instance profile ARN"
  value = var.iam_instance_profile_arn != null ? var.iam_instance_profile_arn : (
    var.create_iam_role ? aws_iam_instance_profile.this[0].arn : null
  )
}

# -----------------------------------------------------------------------------
# AMI
# -----------------------------------------------------------------------------

output "ami_id" {
  description = "AMI ID used by instances"
  value       = local.ami_id
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this ASG"
  value = {
    tier                       = var.tier
    instance_types             = local.instance_types
    min_size                   = local.min_size
    max_size                   = local.max_size
    enable_spot                = local.enable_spot
    on_demand_base_capacity    = local.on_demand_base_capacity
    enable_detailed_monitoring = local.enable_detailed_monitoring
    root_volume_size           = local.root_volume_size
    root_volume_type           = local.root_volume_type
    health_check_type          = var.health_check_type
    instance_refresh_enabled   = var.instance_refresh_enabled
    cpu_scaling_enabled        = local.enable_cpu_scaling
    cpu_target_value           = local.enable_cpu_scaling ? local.cpu_target_value : null
  }
}

# -----------------------------------------------------------------------------
# For CloudWatch Alarms / Scaling Policies
# -----------------------------------------------------------------------------

output "asg_name" {
  description = "ASG name (alias for name, for clarity in alarm configs)"
  value       = aws_autoscaling_group.this.name
}
