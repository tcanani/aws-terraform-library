# =============================================================================
# Terraform Backend Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "S3 bucket name (primary identifier)"
  value       = aws_s3_bucket.state.id
}

output "arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.state.arn
}

output "name" {
  description = "S3 bucket name"
  value       = aws_s3_bucket.state.bucket
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for Terraform backend"
  value = {
    bucket_name         = aws_s3_bucket.state.bucket
    bucket_arn          = aws_s3_bucket.state.arn
    dynamodb_table_name = aws_dynamodb_table.locks.name
    dynamodb_table_arn  = aws_dynamodb_table.locks.arn
    region              = local.region
    kms_key_arn         = local.use_kms_cmk ? aws_kms_key.this[0].arn : null
    encryption_type     = local.encryption_type
    tier                = var.tier
  }
}

# -----------------------------------------------------------------------------
# Backend Config (copy-paste into other projects)
# -----------------------------------------------------------------------------

output "backend_config" {
  description = "Backend configuration values for use in other Terraform projects"
  value = {
    bucket         = aws_s3_bucket.state.bucket
    dynamodb_table = aws_dynamodb_table.locks.name
    region         = local.region
    encrypt        = true
  }
}
