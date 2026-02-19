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
  cache_policy_caching_disabled  = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
  cache_policy_caching_optimized = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  cache_policy_amplify           = "2e54312d-136d-493c-8eb9-b001f22f67d2"
  cache_policy_elemental_media   = "08627262-05a9-4f76-9ded-b50ca2e3a84f"

  # AWS Managed Origin Request Policies
  origin_request_policy_all_viewer                = "216adef6-5c7f-47e4-b989-5492eafa07d3"
  origin_request_policy_cors_custom_origin        = "59781a5b-3903-41f3-afcb-af62929ccde1"
  origin_request_policy_cors_s3_origin            = "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf"
  origin_request_policy_all_viewer_except_host    = "b689b0a8-53d0-40ab-baf2-68738e2966ac"
  origin_request_policy_all_viewer_and_cloudfront = "33f36d7e-f396-46d9-90e0-52428a34d9dc"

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
