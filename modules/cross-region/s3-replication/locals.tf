# =============================================================================
# S3 Cross-Region Replication Module - Locals
# =============================================================================

locals {
  dest_bucket_name = var.destination_bucket_name != null ? var.destination_bucket_name : "${var.source_bucket_id}-replica"
  dest_bucket_arn  = var.create_destination_bucket ? aws_s3_bucket.destination[0].arn : var.destination_bucket_arn

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "s3-replication"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
