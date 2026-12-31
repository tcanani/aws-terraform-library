# =============================================================================
# Secrets Manager Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Secret
# -----------------------------------------------------------------------------

output "id" {
  description = "Secret ID"
  value       = aws_secretsmanager_secret.this.id
}

output "arn" {
  description = "Secret ARN"
  value       = aws_secretsmanager_secret.this.arn
}

output "name" {
  description = "Secret name"
  value       = aws_secretsmanager_secret.this.name
}

output "secret_name" {
  description = "Secret name (alias)"
  value       = aws_secretsmanager_secret.this.name
}

# -----------------------------------------------------------------------------
# Secret Version
# -----------------------------------------------------------------------------

output "version_id" {
  description = "Secret version ID"
  value       = try(aws_secretsmanager_secret_version.this[0].version_id, null)
}

output "version_stage" {
  description = "Secret version stage"
  value       = try(aws_secretsmanager_secret_version.this[0].version_stages, null)
}

# -----------------------------------------------------------------------------
# Secret Value (for initial setup only)
# -----------------------------------------------------------------------------

output "secret_value" {
  description = "Secret value (only for generated passwords, use with caution)"
  value       = local.needs_generation ? random_password.this[0].result : null
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Replication
# -----------------------------------------------------------------------------

output "replica_arns" {
  description = "Map of replica region to ARN"
  value = {
    for r in aws_secretsmanager_secret.this.replica : r.region => r.kms_key_id
  }
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this secret"
  value = {
    tier                    = var.tier
    recovery_window_in_days = local.recovery_window_in_days
    rotation_enabled        = local.rotation_enabled
    rotation_days           = local.rotation_enabled ? local.rotation_days : null
    replica_regions         = [for r in local.replica_regions : r.region]
    kms_encrypted           = var.kms_key_id != null
    has_value               = nonsensitive(local.has_secret_string || local.has_secret_binary || local.needs_generation)
    password_generated      = nonsensitive(local.needs_generation)
  }
}
