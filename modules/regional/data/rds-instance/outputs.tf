# =============================================================================
# RDS Instance Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "RDS instance ID"
  value       = aws_db_instance.this.id
}

output "arn" {
  description = "RDS instance ARN"
  value       = aws_db_instance.this.arn
}

output "name" {
  description = "RDS instance identifier"
  value       = aws_db_instance.this.identifier
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "master_user_secret_arn" {
  description = "Secret ARN for RDS-managed master user password (null if manage_master_user_password is false)"
  value       = var.manage_master_user_password ? aws_db_instance.this.master_user_secret[0].secret_arn : null
}

output "config" {
  description = "Resolved configuration for this RDS instance"
  value = {
    endpoint        = aws_db_instance.this.endpoint
    address         = aws_db_instance.this.address
    port            = aws_db_instance.this.port
    database_name   = aws_db_instance.this.db_name
    master_username = aws_db_instance.this.username
    engine          = aws_db_instance.this.engine
    engine_version  = aws_db_instance.this.engine_version
  }
}
