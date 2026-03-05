# =============================================================================
# CloudFront ALB Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# CloudFront Distribution
# -----------------------------------------------------------------------------

resource "aws_cloudfront_distribution" "this" {
  enabled             = var.enabled
  is_ipv6_enabled     = var.is_ipv6_enabled
  comment             = var.comment != null ? var.comment : "CloudFront for ${var.name} (${var.environment})"
  default_root_object = var.default_root_object
  price_class         = local.price_class
  http_version        = var.http_version
  aliases             = var.aliases
  web_acl_id          = var.web_acl_id

  # ---------------------------------------------------------------------------
  # Origin - ALB
  # ---------------------------------------------------------------------------
  origin {
    domain_name = var.alb_domain_name
    origin_id   = local.origin_id

    custom_origin_config {
      http_port                = 80
      https_port               = 443
      origin_protocol_policy   = var.origin_protocol_policy
      origin_ssl_protocols     = var.origin_ssl_protocols
      origin_read_timeout      = var.origin_read_timeout
      origin_keepalive_timeout = var.origin_keepalive_timeout
    }

    dynamic "custom_header" {
      for_each = var.origin_custom_headers
      content {
        name  = custom_header.value.name
        value = custom_header.value.value
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Origin - S3 (Static Content via OAC)
  # ---------------------------------------------------------------------------
  dynamic "origin" {
    for_each = var.s3_origins
    content {
      domain_name              = origin.value.domain_name
      origin_id                = origin.value.origin_id
      origin_path              = origin.value.origin_path
      origin_access_control_id = coalesce(origin.value.origin_access_control_id, local.oac_id)
    }
  }

  # ---------------------------------------------------------------------------
  # Default Cache Behavior
  # ---------------------------------------------------------------------------
  default_cache_behavior {
    target_origin_id       = local.origin_id
    viewer_protocol_policy = var.viewer_protocol_policy
    allowed_methods        = var.allowed_methods
    cached_methods         = var.cached_methods
    compress               = var.compress

    cache_policy_id            = local.default_cache_policy
    origin_request_policy_id   = local.default_origin_request_policy
    response_headers_policy_id = var.default_response_headers_policy_id

    dynamic "lambda_function_association" {
      for_each = var.lambda_function_associations
      content {
        event_type   = lambda_function_association.value.event_type
        lambda_arn   = lambda_function_association.value.lambda_arn
        include_body = lambda_function_association.value.include_body
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Additional Cache Behaviors
  # ---------------------------------------------------------------------------
  dynamic "ordered_cache_behavior" {
    for_each = var.ordered_cache_behaviors
    content {
      path_pattern           = ordered_cache_behavior.value.path_pattern
      target_origin_id       = coalesce(ordered_cache_behavior.value.target_origin_id, local.origin_id)
      viewer_protocol_policy = ordered_cache_behavior.value.viewer_protocol_policy
      allowed_methods        = ordered_cache_behavior.value.allowed_methods
      cached_methods         = ordered_cache_behavior.value.cached_methods
      compress               = ordered_cache_behavior.value.compress

      cache_policy_id            = ordered_cache_behavior.value.cache_policy_id
      origin_request_policy_id   = ordered_cache_behavior.value.origin_request_policy_id
      response_headers_policy_id = ordered_cache_behavior.value.response_headers_policy_id
    }
  }

  # ---------------------------------------------------------------------------
  # SSL Certificate
  # ---------------------------------------------------------------------------
  viewer_certificate {
    # Use custom certificate if provided, otherwise CloudFront default
    acm_certificate_arn            = var.certificate_arn
    cloudfront_default_certificate = var.certificate_arn == null
    minimum_protocol_version       = var.certificate_arn != null ? var.minimum_protocol_version : null
    ssl_support_method             = var.certificate_arn != null ? "sni-only" : null
  }

  # ---------------------------------------------------------------------------
  # Geo Restrictions
  # ---------------------------------------------------------------------------
  restrictions {
    geo_restriction {
      restriction_type = var.geo_restriction_type
      locations        = var.geo_restriction_locations
    }
  }

  # ---------------------------------------------------------------------------
  # Logging
  # ---------------------------------------------------------------------------
  dynamic "logging_config" {
    for_each = local.logging_enabled ? [1] : []
    content {
      bucket          = var.logging_bucket
      prefix          = var.logging_prefix
      include_cookies = var.logging_include_cookies
    }
  }

  tags = merge(local.tags, {
    Name = "${var.name}-${var.environment}-cloudfront"
  })
}

# -----------------------------------------------------------------------------
# Origin Access Control (for S3 origins)
# -----------------------------------------------------------------------------

resource "aws_cloudfront_origin_access_control" "s3" {
  count = length(var.s3_origins) > 0 ? 1 : 0

  name                              = "${var.name}-${var.environment}-s3-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}
