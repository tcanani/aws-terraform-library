# =============================================================================
# ACM Certificate Module - Locals
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Domain Names
  # ---------------------------------------------------------------------------
  # Build list of SANs including wildcard if enabled
  wildcard_san = var.wildcard ? ["*.${var.domain_name}"] : []

  # Combine user SANs with wildcard
  all_sans = distinct(concat(local.wildcard_san, var.subject_alternative_names))

  # ---------------------------------------------------------------------------
  # Validation
  # ---------------------------------------------------------------------------
  validate_dns = var.validation_method == "DNS" && var.create_validation_records && var.zone_id != null

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "acm"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
