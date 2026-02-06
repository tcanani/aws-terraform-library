# =============================================================================
# Backup Stack Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Vault
# -----------------------------------------------------------------------------

output "vault_id" {
  description = "Backup vault ID"
  value       = module.vault.id
}

output "vault_arn" {
  description = "Backup vault ARN"
  value       = module.vault.arn
}

output "vault_name" {
  description = "Backup vault name"
  value       = module.vault.name
}

# -----------------------------------------------------------------------------
# Plan
# -----------------------------------------------------------------------------

output "plan_id" {
  description = "Backup plan ID"
  value       = module.plan.id
}

output "plan_arn" {
  description = "Backup plan ARN"
  value       = module.plan.arn
}

output "plan_iam_role_arn" {
  description = "IAM role ARN used for backup operations"
  value       = module.plan.iam_role_arn
}

# -----------------------------------------------------------------------------
# Cross-Region
# -----------------------------------------------------------------------------

output "cross_region_plan_id" {
  description = "Cross-region backup plan ID"
  value       = var.enable_cross_region ? module.cross_region[0].id : null
}

output "cross_region_destination_vault_arn" {
  description = "Cross-region destination vault ARN"
  value       = var.enable_cross_region ? module.cross_region[0].destination_vault_arn : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this backup stack"
  value = {
    tier                = var.tier
    vault               = module.vault.config
    plan                = module.plan.config
    cross_region        = var.enable_cross_region
    cross_region_config = var.enable_cross_region ? module.cross_region[0].config : null
  }
}
