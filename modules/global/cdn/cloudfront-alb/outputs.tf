# =============================================================================
# CloudFront ALB Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Distribution
# -----------------------------------------------------------------------------

output "id" {
  description = "Distribution ID"
  value       = aws_cloudfront_distribution.this.id
}

output "arn" {
  description = "Distribution ARN"
  value       = aws_cloudfront_distribution.this.arn
}

output "name" {
  description = "Distribution domain name"
  value       = aws_cloudfront_distribution.this.domain_name
}

output "distribution_id" {
  description = "Distribution ID (alias)"
  value       = aws_cloudfront_distribution.this.id
}

output "domain_name" {
  description = "Distribution domain name"
  value       = aws_cloudfront_distribution.this.domain_name
}

output "hosted_zone_id" {
  description = "CloudFront Route 53 zone ID"
  value       = aws_cloudfront_distribution.this.hosted_zone_id
}

output "etag" {
  description = "Current version of the distribution"
  value       = aws_cloudfront_distribution.this.etag
}

output "status" {
  description = "Distribution status"
  value       = aws_cloudfront_distribution.this.status
}

# -----------------------------------------------------------------------------
# URLs
# -----------------------------------------------------------------------------

output "url" {
  description = "Distribution URL"
  value       = "https://${aws_cloudfront_distribution.this.domain_name}"
}

output "aliases" {
  description = "Distribution CNAMEs"
  value       = aws_cloudfront_distribution.this.aliases
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this distribution"
  value = {
    tier                   = var.tier
    price_class            = local.price_class
    http_version           = var.http_version
    logging_enabled        = local.logging_enabled
    waf_enabled            = var.web_acl_id != null
    custom_ssl             = var.certificate_arn != null
    geo_restriction_type   = var.geo_restriction_type
    origin_protocol_policy = var.origin_protocol_policy
  }
}
