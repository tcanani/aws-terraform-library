# =============================================================================
# S3 Bucket Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Bucket
# -----------------------------------------------------------------------------

output "id" {
  description = "Bucket name"
  value       = aws_s3_bucket.this.id
}

output "arn" {
  description = "Bucket ARN"
  value       = aws_s3_bucket.this.arn
}

output "name" {
  description = "Bucket name (alias for id)"
  value       = aws_s3_bucket.this.bucket
}

output "bucket" {
  description = "Bucket name"
  value       = aws_s3_bucket.this.bucket
}

output "bucket_domain_name" {
  description = "Bucket domain name"
  value       = aws_s3_bucket.this.bucket_domain_name
}

output "bucket_regional_domain_name" {
  description = "Bucket regional domain name"
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}

output "region" {
  description = "AWS region"
  value       = aws_s3_bucket.this.region
}

# -----------------------------------------------------------------------------
# Access
# -----------------------------------------------------------------------------

output "hosted_zone_id" {
  description = "Route 53 hosted zone ID for the bucket"
  value       = aws_s3_bucket.this.hosted_zone_id
}

output "website_endpoint" {
  description = "Website endpoint (if configured)"
  value       = try(aws_s3_bucket.this.website_endpoint, null)
}

output "website_domain" {
  description = "Website domain (if configured)"
  value       = try(aws_s3_bucket.this.website_domain, null)
}

# -----------------------------------------------------------------------------
# Replication
# -----------------------------------------------------------------------------

output "replication_role_arn" {
  description = "IAM role ARN used for replication (if created)"
  value       = local.replication_enabled && var.replication_role_arn == null ? aws_iam_role.replication[0].arn : var.replication_role_arn
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this bucket"
  value = {
    tier                        = var.tier
    versioning_enabled          = local.versioning_enabled
    encryption_type             = var.encryption_type
    bucket_key_enabled          = var.bucket_key_enabled
    block_public_access         = var.block_public_access
    intelligent_tiering_enabled = local.intelligent_tiering_enabled
    access_logging_enabled      = local.access_logging_enabled
    replication_enabled         = local.replication_enabled
    object_lock_enabled         = local.object_lock_enabled
  }
}
