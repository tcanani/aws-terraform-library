# =============================================================================
# AWS Organizations Module - Outputs
# =============================================================================

output "id" {
  description = "Organization ID"
  value       = aws_organizations_organization.this.id
}

output "arn" {
  description = "Organization ARN"
  value       = aws_organizations_organization.this.arn
}

output "name" {
  description = "Organization name (project name)"
  value       = var.name
}

output "master_account_id" {
  description = "Master account ID"
  value       = aws_organizations_organization.this.master_account_id
}

output "master_account_email" {
  description = "Master account email"
  value       = aws_organizations_organization.this.master_account_email
}

output "root_id" {
  description = "Organization root ID"
  value       = aws_organizations_organization.this.roots[0].id
}

# -----------------------------------------------------------------------------
# Organizational Units
# -----------------------------------------------------------------------------

output "organizational_unit_ids" {
  description = "Map of OU names to their IDs"
  value = merge(
    { for name, ou in aws_organizations_organizational_unit.root_level : name => ou.id },
    { for name, ou in aws_organizations_organizational_unit.nested : name => ou.id }
  )
}

output "organizational_unit_arns" {
  description = "Map of OU names to their ARNs"
  value = merge(
    { for name, ou in aws_organizations_organizational_unit.root_level : name => ou.arn },
    { for name, ou in aws_organizations_organizational_unit.nested : name => ou.arn }
  )
}

# -----------------------------------------------------------------------------
# Accounts
# -----------------------------------------------------------------------------

output "account_ids" {
  description = "Map of account names to their IDs"
  value       = { for name, account in aws_organizations_account.this : name => account.id }
}

output "account_arns" {
  description = "Map of account names to their ARNs"
  value       = { for name, account in aws_organizations_account.this : name => account.arn }
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this organization"
  value = {
    tier                          = var.tier
    feature_set                   = var.feature_set
    aws_service_access_principals = local.aws_service_access_principals
    enabled_policy_types          = local.enabled_policy_types
    deny_leave_org_scp            = var.create_deny_leave_org_scp
    deny_root_access_scp          = local.deny_root_access
    ou_count                      = length(local.organizational_units)
    account_count                 = length(var.accounts)
  }
}
