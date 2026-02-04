# =============================================================================
# KMS Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# KMS Key
# -----------------------------------------------------------------------------

resource "aws_kms_key" "this" {
  description              = local.description
  key_usage                = var.key_usage
  customer_master_key_spec = var.key_spec

  is_enabled              = var.is_enabled
  enable_key_rotation     = local.key_rotation_enabled
  rotation_period_in_days = local.key_rotation_enabled ? var.rotation_period_in_days : null
  deletion_window_in_days = local.deletion_window_in_days
  multi_region            = local.multi_region

  policy = local.key_policy

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-key"
  })
}

# -----------------------------------------------------------------------------
# KMS Alias
# -----------------------------------------------------------------------------

resource "aws_kms_alias" "this" {
  count = var.create_alias ? 1 : 0

  name          = "alias/${local.key_alias}"
  target_key_id = aws_kms_key.this.key_id
}

# -----------------------------------------------------------------------------
# KMS Grants
# -----------------------------------------------------------------------------

resource "aws_kms_grant" "this" {
  for_each = { for grant in var.grants : grant.name => grant }

  name              = each.value.name
  key_id            = aws_kms_key.this.key_id
  grantee_principal = each.value.grantee_principal
  operations        = each.value.operations

  dynamic "constraints" {
    for_each = each.value.constraints != null ? [each.value.constraints] : []
    content {
      encryption_context_equals = constraints.value.encryption_context_equals
      encryption_context_subset = constraints.value.encryption_context_subset
    }
  }
}
