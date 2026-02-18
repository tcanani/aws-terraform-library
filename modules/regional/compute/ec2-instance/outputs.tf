# =============================================================================
# EC2 Instance Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Instance
# -----------------------------------------------------------------------------

output "id" {
  description = "EC2 instance ID"
  value       = aws_instance.this.id
}

output "arn" {
  description = "EC2 instance ARN"
  value       = aws_instance.this.arn
}

output "name" {
  description = "EC2 instance name"
  value       = local.instance_name
}

output "private_ip" {
  description = "Private IP address"
  value       = aws_instance.this.private_ip
}

output "public_ip" {
  description = "Public IP (EIP if associated, otherwise instance public IP)"
  value       = local.associate_eip ? aws_eip.this[0].public_ip : aws_instance.this.public_ip
}

# -----------------------------------------------------------------------------
# Elastic IP
# -----------------------------------------------------------------------------

output "eip_id" {
  description = "Elastic IP allocation ID (if created)"
  value       = local.associate_eip ? aws_eip.this[0].id : null
}

output "eip_public_ip" {
  description = "Elastic IP public address (if created)"
  value       = local.associate_eip ? aws_eip.this[0].public_ip : null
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
  description = "AMI ID used by the instance"
  value       = local.ami_id
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this instance"
  value = {
    tier                       = var.tier
    instance_type              = local.instance_type
    root_volume_size           = local.root_volume_size
    root_volume_type           = local.root_volume_type
    associate_eip              = local.associate_eip
    enable_detailed_monitoring = local.enable_detailed_monitoring
  }
}
