# =============================================================================
# Backup Cross-Region Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Destination Backup Vault (in target region)
# -----------------------------------------------------------------------------

resource "aws_backup_vault" "destination" {
  count  = var.create_destination_vault ? 1 : 0
  region = var.destination_region

  name        = local.destination_vault_name
  kms_key_arn = var.destination_kms_key_arn

  tags = merge(local.tags, {
    Name = local.destination_vault_name
    Role = "cross-region-destination"
  })
}

# -----------------------------------------------------------------------------
# IAM Role for Backup
# -----------------------------------------------------------------------------

resource "aws_iam_role" "backup" {
  count = var.create_iam_role ? 1 : 0

  name = "${local.name_prefix}-backup-cross-region-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "backup.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-backup-cross-region-role"
  })
}

resource "aws_iam_role_policy_attachment" "backup" {
  count = var.create_iam_role ? 1 : 0

  role       = aws_iam_role.backup[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_iam_role_policy_attachment" "restore" {
  count = var.create_iam_role ? 1 : 0

  role       = aws_iam_role.backup[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}

# -----------------------------------------------------------------------------
# Backup Plan with Copy Action
# -----------------------------------------------------------------------------

resource "aws_backup_plan" "this" {
  name = "${local.name_prefix}-cross-region-plan"

  rule {
    rule_name         = "${local.name_prefix}-cross-region-rule"
    target_vault_name = var.source_vault_name
    schedule          = var.schedule
    start_window      = 60
    completion_window = 180

    lifecycle {
      delete_after = var.source_delete_after_days
    }

    copy_action {
      destination_vault_arn = local.dest_vault_arn

      lifecycle {
        cold_storage_after = local.destination_cold_storage_after_days
        delete_after       = local.destination_delete_after_days
      }
    }
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-cross-region-plan"
  })
}

# -----------------------------------------------------------------------------
# Backup Selections
# -----------------------------------------------------------------------------

resource "aws_backup_selection" "this" {
  for_each = { for s in var.selections : s.name => s }

  name         = each.value.name
  plan_id      = aws_backup_plan.this.id
  iam_role_arn = local.backup_role_arn

  resources = each.value.resources

  dynamic "selection_tag" {
    for_each = each.value.selection_tags != null ? each.value.selection_tags : []
    content {
      type  = selection_tag.value.type
      key   = selection_tag.value.key
      value = selection_tag.value.value
    }
  }
}

# Without this, a copy that should survive the loss of a region would silently
# stay in the same region as the source.
data "aws_region" "current" {}

check "destination_is_another_region" {
  assert {
    condition     = !var.create_destination_vault || coalesce(var.destination_region, data.aws_region.current.region) != data.aws_region.current.region
    error_message = "The destination is in the same region as the source. Set destination_region."
  }
}
