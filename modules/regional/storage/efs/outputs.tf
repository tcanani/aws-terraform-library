# =============================================================================
# EFS Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "EFS file system ID"
  value       = aws_efs_file_system.this.id
}

output "arn" {
  description = "EFS file system ARN"
  value       = aws_efs_file_system.this.arn
}

output "name" {
  description = "EFS file system name"
  value       = "${local.name_prefix}-efs"
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this EFS file system"
  value = {
    dns_name          = aws_efs_file_system.this.dns_name
    mount_target_ids  = { for k, v in aws_efs_mount_target.this : k => v.id }
    security_group_id = aws_security_group.efs.id
    access_point_ids  = { for k, v in aws_efs_access_point.this : k => v.id }
    performance_mode  = local.performance_mode
    throughput_mode   = local.throughput_mode
    encrypted         = var.encrypted
    backup_enabled    = local.enable_backup
    tier              = var.tier
  }
}
