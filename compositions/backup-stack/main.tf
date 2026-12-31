# =============================================================================
# Backup Stack Composition - Main
# =============================================================================
# Combines: Backup Vault, Backup Plan, Cross-Region Backup
# =============================================================================

# -----------------------------------------------------------------------------
# Backup Vault
# -----------------------------------------------------------------------------

module "vault" {
  source  = "app.terraform.io/canani/module-backup-vault/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  kms_key_arn       = var.kms_key_arn
  enable_vault_lock = var.vault_lock_enabled

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Backup Plan
# -----------------------------------------------------------------------------

module "plan" {
  source  = "app.terraform.io/canani/module-backup-plan/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vault_name        = module.vault.name
  schedule          = var.schedule
  delete_after_days = var.delete_after_days
  selections        = var.selections
  create_iam_role   = var.create_iam_role

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Cross-Region Backup
# -----------------------------------------------------------------------------

module "cross_region" {
  source  = "app.terraform.io/canani/module-backup-cross-region/aws"
  version = "~> 1.0"
  count  = var.enable_cross_region ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  source_vault_name     = module.vault.name
  destination_vault_arn = var.destination_vault_arn
  destination_region    = var.destination_region

  create_destination_vault = var.destination_vault_arn == null

  selections      = var.selections
  create_iam_role = var.create_iam_role

  tags = local.tags
}
