# =============================================================================
# Multi-Account Foundation Blueprint - Main
# =============================================================================
# Full multi-account foundation:
#   Organization → Security Baseline (Account Baseline + GuardDuty + CloudTrail)
#
# This blueprint is designed to run in the management account.
# It creates the organization structure and applies security baselines.
# =============================================================================

# -----------------------------------------------------------------------------
# AWS Organizations
# -----------------------------------------------------------------------------

module "organization" {
  source = "../../modules/global/account/organization"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  accounts                 = var.accounts
  service_control_policies = var.custom_scps

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Security Baseline (Management Account)
# -----------------------------------------------------------------------------

module "security_baseline" {
  source = "../../compositions/security-baseline"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  account_alias  = var.security_account_alias
  ebs_kms_key_id = var.ebs_kms_key_id

  # GuardDuty
  create_guardduty             = true
  guardduty_is_org_admin       = local.is_org_admin
  guardduty_admin_account_id   = var.guardduty_admin_account_id
  guardduty_member_account_ids = var.guardduty_member_account_ids

  # CloudTrail
  create_cloudtrail       = true
  cloudtrail_is_org_trail = local.is_org_trail
  cloudtrail_kms_key_id   = var.cloudtrail_kms_key_id

  # Notifications
  sns_topic_arn = var.sns_topic_arn

  tags = local.tags

  depends_on = [module.organization]
}
