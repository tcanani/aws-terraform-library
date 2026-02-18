# =============================================================================
# Transit Gateway Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      auto_accept_shared_attachments = false
      dns_support                    = true
      enable_ram_sharing             = false
    }
    starter = {
      auto_accept_shared_attachments = false
      dns_support                    = true
      enable_ram_sharing             = false
    }
    standard = {
      auto_accept_shared_attachments = true
      dns_support                    = true
      enable_ram_sharing             = false
    }
    enterprise = {
      auto_accept_shared_attachments = true
      dns_support                    = true
      enable_ram_sharing             = true
    }
  }

  defaults = {
    auto_accept_shared_attachments = false
    dns_support                    = true
    enable_ram_sharing             = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  auto_accept_shared_attachments = coalesce(var.auto_accept_shared_attachments, local.tier_config.auto_accept_shared_attachments)
  dns_support                    = coalesce(var.dns_support, local.tier_config.dns_support)
  enable_ram_sharing             = coalesce(var.enable_ram_sharing, local.tier_config.enable_ram_sharing)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "transit-gateway"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
