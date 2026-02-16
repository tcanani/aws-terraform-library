# =============================================================================
# Web Tier Composition - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    free = {
      instance_type       = "t3.micro"
      min_size            = 1
      max_size            = 1
      desired_capacity    = 1
      deletion_protection = false
    }
    starter = {
      instance_type       = "t3.micro"
      min_size            = 1
      max_size            = 2
      desired_capacity    = 1
      deletion_protection = false
    }
    standard = {
      instance_type       = "t3.small"
      min_size            = 2
      max_size            = 6
      desired_capacity    = 2
      deletion_protection = false
    }
    enterprise = {
      instance_type       = "t3.medium"
      min_size            = 3
      max_size            = 10
      desired_capacity    = 3
      deletion_protection = true
    }
  }

  defaults = local.tier_defaults.standard

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  instance_type       = coalesce(var.instance_type, local.tier_config.instance_type)
  min_size            = coalesce(var.min_size, local.tier_config.min_size)
  max_size            = coalesce(var.max_size, local.tier_config.max_size)
  desired_capacity    = coalesce(var.desired_capacity, local.tier_config.desired_capacity)
  deletion_protection = coalesce(var.enable_deletion_protection, local.tier_config.deletion_protection)

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "web-tier"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
