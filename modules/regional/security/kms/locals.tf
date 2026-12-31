# =============================================================================
# KMS Module - Locals (Tier Resolution)
# =============================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enable_key_rotation     = false
      deletion_window_in_days = 7
      multi_region            = false
    }
    starter = {
      enable_key_rotation     = true
      deletion_window_in_days = 7
      multi_region            = false
    }
    standard = {
      enable_key_rotation     = true
      deletion_window_in_days = 14
      multi_region            = false
    }
    enterprise = {
      enable_key_rotation     = true
      deletion_window_in_days = 30
      multi_region            = true
    }
  }

  defaults = {
    enable_key_rotation     = true
    deletion_window_in_days = 7
    multi_region            = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enable_key_rotation     = coalesce(var.enable_key_rotation, local.tier_config.enable_key_rotation)
  deletion_window_in_days = coalesce(var.deletion_window_in_days, local.tier_config.deletion_window_in_days)
  multi_region            = coalesce(var.multi_region, local.tier_config.multi_region)

  # Key rotation only supported for symmetric keys
  key_rotation_enabled = local.enable_key_rotation && var.key_spec == "SYMMETRIC_DEFAULT"

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  key_alias   = var.alias_name != null ? var.alias_name : local.name_prefix

  description = coalesce(
    var.description,
    "KMS key for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Key Policy
  # ---------------------------------------------------------------------------
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.region

  # Build policy using jsonencode to avoid type issues
  key_policy = var.key_policy != null ? var.key_policy : (
    var.enable_default_policy || length(var.key_administrators) > 0 || length(var.key_users) > 0 || length(var.key_service_users) > 0 ? jsonencode({
      Version = "2012-10-17"
      Statement = concat(
        # Root account permissions
        var.enable_default_policy ? [
          {
            Sid    = "EnableRootAccountPermissions"
            Effect = "Allow"
            Principal = {
              AWS = "arn:aws:iam::${local.account_id}:root"
            }
            Action   = "kms:*"
            Resource = "*"
          }
        ] : [],
        # Key administrators
        length(var.key_administrators) > 0 ? [
          {
            Sid    = "AllowKeyAdministration"
            Effect = "Allow"
            Principal = {
              AWS = var.key_administrators
            }
            Action = [
              "kms:Create*",
              "kms:Describe*",
              "kms:Enable*",
              "kms:List*",
              "kms:Put*",
              "kms:Update*",
              "kms:Revoke*",
              "kms:Disable*",
              "kms:Get*",
              "kms:Delete*",
              "kms:TagResource",
              "kms:UntagResource",
              "kms:ScheduleKeyDeletion",
              "kms:CancelKeyDeletion"
            ]
            Resource = "*"
          }
        ] : [],
        # Key users
        flatten([for _ in range(length(var.key_users) > 0 ? 1 : 0) : [
          {
            Sid    = "AllowKeyUsage"
            Effect = "Allow"
            Principal = {
              AWS = var.key_users
            }
            Action = [
              "kms:Encrypt",
              "kms:Decrypt",
              "kms:ReEncrypt*",
              "kms:GenerateDataKey*",
              "kms:DescribeKey"
            ]
            Resource = "*"
          },
          {
            Sid    = "AllowAttachmentOfPersistentResources"
            Effect = "Allow"
            Principal = {
              AWS = var.key_users
            }
            Action = [
              "kms:CreateGrant",
              "kms:ListGrants",
              "kms:RevokeGrant"
            ]
            Resource = "*"
            Condition = {
              Bool = {
                "kms:GrantIsForAWSResource" = "true"
              }
            }
          }
        ]]),
        # Service users
        length(var.key_service_users) > 0 ? [
          {
            Sid    = "AllowServiceUsage"
            Effect = "Allow"
            Principal = {
              Service = var.key_service_users
            }
            Action = [
              "kms:Encrypt",
              "kms:Decrypt",
              "kms:ReEncrypt*",
              "kms:GenerateDataKey*",
              "kms:DescribeKey"
            ]
            Resource = "*"
          }
        ] : []
      )
    }) : null
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "kms"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
