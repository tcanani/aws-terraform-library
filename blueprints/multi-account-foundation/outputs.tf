# =============================================================================
# Multi-Account Foundation Blueprint - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Organization
# -----------------------------------------------------------------------------

output "organization_id" {
  description = "Organization ID"
  value       = module.organization.id
}

output "organization_arn" {
  description = "Organization ARN"
  value       = module.organization.arn
}

output "master_account_id" {
  description = "Master account ID"
  value       = module.organization.master_account_id
}

output "root_id" {
  description = "Organization root ID"
  value       = module.organization.root_id
}

output "organizational_unit_ids" {
  description = "Map of OU names to their IDs"
  value       = module.organization.organizational_unit_ids
}

output "account_ids" {
  description = "Map of account names to their IDs"
  value       = module.organization.account_ids
}

# -----------------------------------------------------------------------------
# Security
# -----------------------------------------------------------------------------

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = module.security_baseline.guardduty_detector_id
}

output "cloudtrail_arn" {
  description = "CloudTrail trail ARN"
  value       = module.security_baseline.cloudtrail_arn
}

output "cloudtrail_s3_bucket_name" {
  description = "CloudTrail S3 bucket name"
  value       = module.security_baseline.cloudtrail_s3_bucket_name
}

# -----------------------------------------------------------------------------
# SSO Permission Sets
# -----------------------------------------------------------------------------

output "sso_permission_set_arns" {
  description = "Map of SSO permission set names to ARNs"
  value       = var.enable_sso ? { for k, v in module.sso_permission_set : k => v.arn } : {}
}

# -----------------------------------------------------------------------------
# Security Hub
# -----------------------------------------------------------------------------

output "security_hub_arn" {
  description = "Security Hub ARN"
  value       = var.enable_security_hub_aggregation ? module.security_hub[0].arn : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration summary"
  value = {
    blueprint                       = "multi-account-foundation"
    tier                            = var.tier
    environment                     = var.environment
    organization                    = module.organization.config
    security                        = module.security_baseline.config
    sso_enabled                     = var.enable_sso
    sso_permission_sets             = var.enable_sso ? { for k, v in module.sso_permission_set : k => v.config } : {}
    security_hub_aggregation        = var.enable_security_hub_aggregation
    security_hub_aggregation_config = var.enable_security_hub_aggregation ? module.security_hub[0].config : null
  }
}
