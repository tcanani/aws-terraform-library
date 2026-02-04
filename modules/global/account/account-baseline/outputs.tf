# =============================================================================
# Account Baseline Module - Outputs
# =============================================================================

output "id" {
  description = "Account alias (if set) or name"
  value       = var.account_alias != null ? var.account_alias : var.name
}

output "arn" {
  description = "Not applicable for account baseline - returns null"
  value       = null
}

output "name" {
  description = "Account baseline name"
  value       = var.name
}

output "account_alias" {
  description = "IAM account alias"
  value       = var.account_alias
}

output "ebs_encryption_enabled" {
  description = "Whether default EBS encryption is enabled"
  value       = var.enable_ebs_encryption
}

output "s3_public_access_blocked" {
  description = "Whether S3 account-level public access is blocked"
  value       = var.enable_s3_public_access_block
}

output "imdsv2_enforced" {
  description = "Whether IMDSv2 is enforced for new instances"
  value       = local.enforce_imdsv2
}

output "config" {
  description = "Resolved configuration for this account baseline"
  value = {
    tier                      = var.tier
    password_min_length       = local.password_min_length
    password_max_age          = local.password_max_age
    password_reuse_prevention = local.password_reuse_prevention
    ebs_encryption            = var.enable_ebs_encryption
    s3_public_access_blocked  = var.enable_s3_public_access_block
    imdsv2_enforced           = local.enforce_imdsv2
  }
}
