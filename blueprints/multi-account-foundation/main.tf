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
  source  = "app.terraform.io/canani/module-organization/aws"
  version = "~> 1.0"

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
  source  = "app.terraform.io/canani/composition-security-baseline/aws"
  version = "~> 1.0"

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

# -----------------------------------------------------------------------------
# SSO Permission Sets
# -----------------------------------------------------------------------------

module "sso_permission_set" {
  source  = "app.terraform.io/canani/module-sso-permission-set/aws"
  version = "~> 1.0"
  for_each = var.enable_sso ? var.sso_permission_sets : {}

  name        = "${var.name}-${each.key}"
  environment = var.environment
  tier        = var.tier

  instance_arn        = var.sso_instance_arn
  description         = each.value.description
  session_duration    = each.value.session_duration
  managed_policy_arns = each.value.managed_policy_arns
  inline_policy       = each.value.inline_policy
  account_assignments = each.value.account_assignments

  tags = local.tags

  depends_on = [module.organization]
}

# -----------------------------------------------------------------------------
# Security Hub (Organization Aggregation)
# -----------------------------------------------------------------------------

module "security_hub" {
  source  = "app.terraform.io/canani/module-security-hub/aws"
  version = "~> 1.0"
  count  = var.enable_security_hub_aggregation ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  enable_organization_admin = true
  admin_account_id          = var.security_hub_admin_account_id

  enable_finding_aggregator = true

  tags = local.tags

  depends_on = [module.organization]
}
