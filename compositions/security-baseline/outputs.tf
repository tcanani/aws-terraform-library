# =============================================================================
# Security Baseline Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Account Baseline
# -----------------------------------------------------------------------------

output "account_alias" {
  description = "AWS account alias"
  value       = module.account_baseline.account_alias
}

output "ebs_encryption_enabled" {
  description = "Whether default EBS encryption is enabled"
  value       = module.account_baseline.ebs_encryption_enabled
}

output "s3_public_access_blocked" {
  description = "Whether S3 account-level public access is blocked"
  value       = module.account_baseline.s3_public_access_blocked
}

output "imdsv2_enforced" {
  description = "Whether IMDSv2 is enforced"
  value       = module.account_baseline.imdsv2_enforced
}

# -----------------------------------------------------------------------------
# GuardDuty
# -----------------------------------------------------------------------------

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = var.create_guardduty ? module.guardduty[0].id : null
}

output "guardduty_detector_arn" {
  description = "GuardDuty detector ARN"
  value       = var.create_guardduty ? module.guardduty[0].arn : null
}

# -----------------------------------------------------------------------------
# CloudTrail
# -----------------------------------------------------------------------------

output "cloudtrail_arn" {
  description = "CloudTrail trail ARN"
  value       = var.create_cloudtrail ? module.cloudtrail[0].arn : null
}

output "cloudtrail_s3_bucket_name" {
  description = "CloudTrail S3 bucket name"
  value       = var.create_cloudtrail ? module.cloudtrail[0].s3_bucket_name : null
}

output "cloudtrail_log_group_name" {
  description = "CloudTrail CloudWatch log group name"
  value       = var.create_cloudtrail ? module.cloudtrail[0].cloudwatch_log_group_name : null
}

# -----------------------------------------------------------------------------
# Security Hub
# -----------------------------------------------------------------------------

output "security_hub_id" {
  description = "Security Hub account ID"
  value       = var.enable_security_hub ? module.security_hub[0].id : null
}

output "security_hub_arn" {
  description = "Security Hub ARN"
  value       = var.enable_security_hub ? module.security_hub[0].arn : null
}

# -----------------------------------------------------------------------------
# Config Rules
# -----------------------------------------------------------------------------

output "config_rules_id" {
  description = "Config recorder ID"
  value       = var.enable_config_rules ? module.config_rules[0].id : null
}

output "config_rules_config" {
  description = "AWS Config resolved configuration"
  value       = var.enable_config_rules ? module.config_rules[0].config : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this security baseline"
  value = {
    tier                 = var.tier
    account_baseline     = module.account_baseline.config
    guardduty_enabled    = var.create_guardduty
    guardduty            = var.create_guardduty ? module.guardduty[0].config : null
    cloudtrail_enabled   = var.create_cloudtrail
    cloudtrail           = var.create_cloudtrail ? module.cloudtrail[0].config : null
    security_hub_enabled = var.enable_security_hub
    security_hub         = var.enable_security_hub ? module.security_hub[0].config : null
    config_rules_enabled = var.enable_config_rules
    config_rules         = var.enable_config_rules ? module.config_rules[0].config : null
  }
}
