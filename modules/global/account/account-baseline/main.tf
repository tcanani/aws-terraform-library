# =============================================================================
# Account Baseline Module - Main
# =============================================================================
# Applies account-level security best practices:
#   - IAM password policy
#   - Default EBS encryption
#   - S3 public access block
#   - IMDSv2 enforcement
# =============================================================================

# -----------------------------------------------------------------------------
# Account Alias
# -----------------------------------------------------------------------------

resource "aws_iam_account_alias" "this" {
  count = var.account_alias != null ? 1 : 0

  account_alias = var.account_alias
}

# -----------------------------------------------------------------------------
# IAM Password Policy
# -----------------------------------------------------------------------------

resource "aws_iam_account_password_policy" "this" {
  count = var.create_password_policy ? 1 : 0

  minimum_password_length        = local.password_min_length
  require_uppercase_characters   = var.password_require_uppercase
  require_lowercase_characters   = var.password_require_lowercase
  require_numbers                = var.password_require_numbers
  require_symbols                = var.password_require_symbols
  max_password_age               = local.password_max_age
  password_reuse_prevention      = local.password_reuse_prevention
  allow_users_to_change_password = true
  hard_expiry                    = false
}

# -----------------------------------------------------------------------------
# Default EBS Encryption
# -----------------------------------------------------------------------------

resource "aws_ebs_encryption_by_default" "this" {
  count = var.enable_ebs_encryption ? 1 : 0

  enabled = true
}

resource "aws_ebs_default_kms_key" "this" {
  count = var.enable_ebs_encryption && var.ebs_kms_key_id != null ? 1 : 0

  key_arn = var.ebs_kms_key_id
}

# -----------------------------------------------------------------------------
# S3 Account-Level Public Access Block
# -----------------------------------------------------------------------------

resource "aws_s3_account_public_access_block" "this" {
  count = var.enable_s3_public_access_block ? 1 : 0

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# -----------------------------------------------------------------------------
# EC2 Instance Metadata Defaults (IMDSv2)
# -----------------------------------------------------------------------------

resource "aws_ec2_instance_metadata_defaults" "this" {
  count = local.enforce_imdsv2 ? 1 : 0

  http_tokens                 = "required"
  http_put_response_hop_limit = 2
}
