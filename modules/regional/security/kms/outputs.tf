# =============================================================================
# KMS Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "KMS key ID"
  value       = aws_kms_key.this.key_id
}

output "arn" {
  description = "KMS key ARN"
  value       = aws_kms_key.this.arn
}

output "name" {
  description = "KMS key alias name"
  value       = var.create_alias ? aws_kms_alias.this[0].name : null
}

# -----------------------------------------------------------------------------
# Key Details
# -----------------------------------------------------------------------------

output "key_id" {
  description = "KMS key ID (alias for id)"
  value       = aws_kms_key.this.key_id
}

output "alias_arn" {
  description = "KMS alias ARN"
  value       = var.create_alias ? aws_kms_alias.this[0].arn : null
}

output "alias_name" {
  description = "KMS alias name (without alias/ prefix)"
  value       = var.create_alias ? local.key_alias : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this KMS key"
  value = {
    tier                    = var.tier
    key_usage               = var.key_usage
    key_spec                = var.key_spec
    enable_key_rotation     = local.key_rotation_enabled
    deletion_window_in_days = local.deletion_window_in_days
    multi_region            = local.multi_region
    is_enabled              = var.is_enabled
  }
}

# -----------------------------------------------------------------------------
# For Resource Encryption
# -----------------------------------------------------------------------------

output "key_arn" {
  description = "KMS key ARN (alias for arn, for clarity in encryption configs)"
  value       = aws_kms_key.this.arn
}
