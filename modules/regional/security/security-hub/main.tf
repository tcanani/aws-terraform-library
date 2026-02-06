# =============================================================================
# Security Hub Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Security Hub Account
# -----------------------------------------------------------------------------

resource "aws_securityhub_account" "this" {
  enable_default_standards = false

  control_finding_generator = "SECURITY_CONTROL"
  auto_enable_controls      = true
}

# -----------------------------------------------------------------------------
# Standards Subscriptions
# -----------------------------------------------------------------------------

resource "aws_securityhub_standards_subscription" "this" {
  for_each = local.standards_map

  standards_arn = each.value

  depends_on = [aws_securityhub_account.this]
}

# -----------------------------------------------------------------------------
# Finding Aggregator (Cross-Region)
# -----------------------------------------------------------------------------

resource "aws_securityhub_finding_aggregator" "this" {
  count = local.enable_finding_aggregator ? 1 : 0

  linking_mode      = var.aggregator_linking_mode
  specified_regions = var.aggregator_linking_mode != "ALL_REGIONS" ? var.aggregator_specified_regions : null

  depends_on = [aws_securityhub_account.this]
}

# -----------------------------------------------------------------------------
# Organization Admin Account
# -----------------------------------------------------------------------------

resource "aws_securityhub_organization_admin_account" "this" {
  count = var.enable_organization_admin && var.admin_account_id != null ? 1 : 0

  admin_account_id = var.admin_account_id

  depends_on = [aws_securityhub_account.this]
}

# -----------------------------------------------------------------------------
# Organization Configuration
# -----------------------------------------------------------------------------

resource "aws_securityhub_organization_configuration" "this" {
  count = var.enable_organization_admin ? 1 : 0

  auto_enable           = var.auto_enable_new_accounts
  auto_enable_standards = "DEFAULT"

  depends_on = [aws_securityhub_organization_admin_account.this]
}
