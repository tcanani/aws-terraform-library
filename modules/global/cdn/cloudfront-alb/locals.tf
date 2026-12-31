# =============================================================================
# CloudFront ALB Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      price_class     = "PriceClass_100" # US, Canada, Europe only
      logging_enabled = false
    }
    starter = {
      price_class     = "PriceClass_100" # US, Canada, Europe only
      logging_enabled = false
    }
    standard = {
      price_class     = "PriceClass_200" # US, Canada, Europe, Asia, Middle East, Africa
      logging_enabled = true
    }
    enterprise = {
      price_class     = "PriceClass_All" # All edge locations
      logging_enabled = true
    }
  }

  defaults = {
    price_class     = "PriceClass_100"
    logging_enabled = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  price_class     = coalesce(var.price_class, local.tier_config.price_class)
  logging_enabled = coalesce(var.logging_enabled, local.tier_config.logging_enabled) && var.logging_bucket != null

  # ---------------------------------------------------------------------------
  # Managed Policy IDs
  # ---------------------------------------------------------------------------
  # AWS Managed Cache Policies
  cache_policy_caching_disabled = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"

  # AWS Managed Origin Request Policies
  origin_request_policy_all_viewer = "216adef6-5c7f-47e4-b989-5492eafa07d3"

  # Default policies for ALB (dynamic content)
  default_cache_policy          = coalesce(var.default_cache_policy_id, local.cache_policy_caching_disabled)
  default_origin_request_policy = coalesce(var.default_origin_request_policy_id, local.origin_request_policy_all_viewer)

  # ---------------------------------------------------------------------------
  # S3 Origin Access Control
  # ---------------------------------------------------------------------------
  oac_id = length(var.s3_origins) > 0 ? aws_cloudfront_origin_access_control.s3[0].id : null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  origin_id = "${var.name}-${var.environment}-alb"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "cloudfront-alb"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
