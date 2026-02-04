# =============================================================================
# S3 Cross-Region Replication Module - Outputs
# =============================================================================

output "id" {
  description = "Replication configuration ID"
  value       = aws_s3_bucket_replication_configuration.this.id
}

output "arn" {
  description = "Destination bucket ARN"
  value       = local.dest_bucket_arn
}

output "name" {
  description = "Destination bucket name"
  value       = var.create_destination_bucket ? aws_s3_bucket.destination[0].id : null
}

output "destination_bucket_arn" {
  description = "Destination bucket ARN"
  value       = local.dest_bucket_arn
}

output "destination_bucket_name" {
  description = "Destination bucket name"
  value       = var.create_destination_bucket ? aws_s3_bucket.destination[0].id : null
}

output "replication_role_arn" {
  description = "IAM role ARN used for replication"
  value       = aws_iam_role.replication.arn
}

output "config" {
  description = "Resolved configuration for this replication"
  value = {
    tier                      = var.tier
    source_bucket             = var.source_bucket_id
    destination_created       = var.create_destination_bucket
    destination_storage_class = var.destination_storage_class
    prefix_filter             = var.prefix_filter
    delete_marker_replication = var.replicate_delete_markers
  }
}
