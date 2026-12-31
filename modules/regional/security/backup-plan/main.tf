# =============================================================================
# Backup Plan Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role for Backup
# -----------------------------------------------------------------------------

resource "aws_iam_role" "backup" {
  count = var.create_iam_role ? 1 : 0

  name = "${local.name_prefix}-backup-role"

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
    Name = "${local.name_prefix}-backup-role"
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
# Backup Plan
# -----------------------------------------------------------------------------

resource "aws_backup_plan" "this" {
  name = "${local.name_prefix}-backup-plan"

  rule {
    rule_name                = "${local.name_prefix}-backup-rule"
    target_vault_name        = var.vault_name
    schedule                 = local.schedule
    start_window             = var.start_window_minutes
    completion_window        = var.completion_window_minutes
    enable_continuous_backup = local.enable_continuous_backup && !local.separate_continuous_rule

    lifecycle {
      cold_storage_after = local.cold_storage_after_days
      delete_after       = local.delete_after_days
    }
  }

  dynamic "rule" {
    for_each = local.separate_continuous_rule ? [1] : []
    content {
      rule_name                = "${local.name_prefix}-continuous-rule"
      target_vault_name        = var.vault_name
      schedule                 = local.schedule
      start_window             = var.start_window_minutes
      completion_window        = var.completion_window_minutes
      enable_continuous_backup = true

      lifecycle {
        delete_after = min(local.delete_after_days, local.continuous_max_days)
      }
    }
  }

  lifecycle {
    precondition {
      condition     = local.cold_storage_after_days == null || local.delete_after_days >= coalesce(local.cold_storage_after_days, 0) + 90
      error_message = "delete_after_days must be at least 90 days after cold_storage_after_days: AWS Backup keeps recovery points in cold storage for 90 days or more."
    }
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-backup-plan"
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
