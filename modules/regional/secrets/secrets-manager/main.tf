# =============================================================================
# Secrets Manager Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Password Generation
# -----------------------------------------------------------------------------

resource "random_password" "this" {
  count = local.needs_generation ? 1 : 0

  length           = var.password_length
  special          = var.password_special
  override_special = var.password_override_special
}

# -----------------------------------------------------------------------------
# Secret
# -----------------------------------------------------------------------------

resource "aws_secretsmanager_secret" "this" {
  name        = local.secret_name
  description = var.description != null ? var.description : "Secret for ${var.name} (${var.environment})"

  kms_key_id                     = var.kms_key_id
  recovery_window_in_days        = local.recovery_window_in_days
  force_overwrite_replica_secret = var.force_overwrite_replica_secret

  # Replica regions
  dynamic "replica" {
    for_each = local.replica_regions
    content {
      region     = replica.value.region
      kms_key_id = replica.value.kms_key_id
    }
  }

  tags = merge(local.tags, {
    Name = local.secret_name
  })
}

# -----------------------------------------------------------------------------
# Secret Version
# -----------------------------------------------------------------------------

resource "aws_secretsmanager_secret_version" "this" {
  count = local.has_secret_string || local.has_secret_binary || local.needs_generation ? 1 : 0

  secret_id = aws_secretsmanager_secret.this.id

  secret_string = local.has_secret_string ? var.secret_string : (
    local.needs_generation ? random_password.this[0].result : null
  )
  secret_binary = local.has_secret_binary ? var.secret_binary : null

  lifecycle {
    ignore_changes = [
      secret_string,
      secret_binary,
    ]
  }
}

# -----------------------------------------------------------------------------
# Rotation
# -----------------------------------------------------------------------------

resource "aws_secretsmanager_secret_rotation" "this" {
  count = local.rotation_enabled ? 1 : 0

  secret_id           = aws_secretsmanager_secret.this.id
  rotation_lambda_arn = var.rotation_lambda_arn

  rotation_rules {
    automatically_after_days = local.rotation_days
  }
}

# -----------------------------------------------------------------------------
# Resource Policy
# -----------------------------------------------------------------------------

resource "aws_secretsmanager_secret_policy" "this" {
  count = var.policy != null ? 1 : 0

  secret_arn = aws_secretsmanager_secret.this.arn
  policy     = var.policy
}
