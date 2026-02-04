# =============================================================================
# Common Tags Module
# =============================================================================
# Standardizes tags across all resources in the library.
# =============================================================================

locals {
  default_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Library     = "aws-terraform-library"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  # Merge default tags with user-provided tags
  # User tags take precedence
  tags = merge(local.default_tags, var.tags)
}
