# =============================================================================
# Security Baseline Composition - Main
# =============================================================================
# Combines: Account Baseline, GuardDuty, CloudTrail
# =============================================================================

# -----------------------------------------------------------------------------
# Account Baseline
# -----------------------------------------------------------------------------

module "account_baseline" {
  source = "../../modules/global/account/account-baseline"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  account_alias  = var.account_alias
  ebs_kms_key_id = var.ebs_kms_key_id

  tags = local.tags
}

# -----------------------------------------------------------------------------
# GuardDuty
# -----------------------------------------------------------------------------

module "guardduty" {
  source = "../../modules/regional/security/guardduty"
  count  = var.create_guardduty ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  is_organization_admin = var.guardduty_is_org_admin
  admin_account_id      = var.guardduty_admin_account_id
  member_account_ids    = var.guardduty_member_account_ids

  sns_topic_arn = var.sns_topic_arn

  tags = local.tags
}

# -----------------------------------------------------------------------------
# CloudTrail
# -----------------------------------------------------------------------------

module "cloudtrail" {
  source = "../../modules/regional/security/cloudtrail"
  count  = var.create_cloudtrail ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  is_organization_trail = var.cloudtrail_is_org_trail
  s3_bucket_name        = var.cloudtrail_s3_bucket_name
  create_s3_bucket      = var.cloudtrail_s3_bucket_name == null
  s3_kms_key_id         = var.cloudtrail_kms_key_id

  sns_topic_arn = var.sns_topic_arn

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Security Hub
# -----------------------------------------------------------------------------

module "security_hub" {
  source = "../../modules/regional/security/security-hub"
  count  = var.enable_security_hub ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  standards = var.security_hub_standards

  tags = local.tags
}

# -----------------------------------------------------------------------------
# AWS Config Rules
# -----------------------------------------------------------------------------

module "config_rules" {
  source = "../../modules/regional/security/config-rules"
  count  = var.enable_config_rules ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  s3_bucket_name   = var.config_s3_bucket_name
  create_s3_bucket = var.config_s3_bucket_name == null
  managed_rules    = var.config_managed_rules

  tags = local.tags
}
