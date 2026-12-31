# =============================================================================
# Backup Cross-Account Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Destination Backup Vault (in target account)
# -----------------------------------------------------------------------------

resource "aws_backup_vault" "destination" {
  provider = aws.destination
  count    = var.create_destination_vault ? 1 : 0

  name        = local.destination_vault_name
  kms_key_arn = var.destination_kms_key_arn

  tags = merge(local.tags, {
    Name = local.destination_vault_name
    Role = "cross-account-destination"
  })
}

# -----------------------------------------------------------------------------
# Vault Policy for Cross-Account Access
# -----------------------------------------------------------------------------

resource "aws_backup_vault_policy" "this" {
  provider = aws.destination
  count    = var.create_destination_vault ? 1 : 0

  backup_vault_name = aws_backup_vault.destination[0].name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCrossAccountCopy"
        Effect = "Allow"
        Principal = {
          AWS = [for id in local.all_allowed_account_ids : "arn:aws:iam::${id}:root"]
        }
        Action = [
          "backup:CopyIntoBackupVault",
        ]
        Resource = "*"
      },
      {
        Sid    = "AllowCrossAccountDescribe"
        Effect = "Allow"
        Principal = {
          AWS = [for id in local.all_allowed_account_ids : "arn:aws:iam::${id}:root"]
        }
        Action = [
          "backup:DescribeBackupVault",
        ]
        Resource = aws_backup_vault.destination[0].arn
      }
    ]
  })
}

# -----------------------------------------------------------------------------
# IAM Role for Cross-Account Backup
# -----------------------------------------------------------------------------

resource "aws_iam_role" "backup" {
  count = var.create_iam_role ? 1 : 0

  name = "${local.name_prefix}-backup-cross-account-role"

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
    Name = "${local.name_prefix}-backup-cross-account-role"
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

resource "aws_iam_role_policy" "cross_account_copy" {
  count = var.create_iam_role ? 1 : 0

  name = "${local.name_prefix}-cross-account-copy"
  role = aws_iam_role.backup[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "backup:CopyIntoBackupVault",
          "backup:StartCopyJob",
        ]
        Resource = local.dest_vault_arn
      },
      {
        Effect = "Allow"
        Action = [
          "backup:DescribeBackupVault",
          "backup:GetBackupVaultAccessPolicy",
        ]
        Resource = local.dest_vault_arn
      }
    ]
  })
}

# -----------------------------------------------------------------------------
# Backup Plan with Cross-Account Copy Action
# -----------------------------------------------------------------------------

resource "aws_backup_plan" "this" {
  name = "${local.name_prefix}-cross-account-plan"

  rule {
    rule_name         = "${local.name_prefix}-cross-account-rule"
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
        delete_after = local.destination_delete_after_days
      }
    }
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-cross-account-plan"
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

# Without this, a copy that should survive the loss of the account would
# silently stay in it.
data "aws_caller_identity" "current" {}

data "aws_caller_identity" "destination" {
  provider = aws.destination
}

check "destination_is_another_account" {
  assert {
    condition     = !var.create_destination_vault || data.aws_caller_identity.destination.account_id != data.aws_caller_identity.current.account_id
    error_message = "The destination is the same account as the source. Point the aws.destination provider to the other account."
  }
}
