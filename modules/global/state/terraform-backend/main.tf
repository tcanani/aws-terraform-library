# =============================================================================
# Terraform Backend Module - Main
# =============================================================================

# -----------------------------------------------------------------------------
# KMS Key (Enterprise: customer-managed key for state encryption)
# -----------------------------------------------------------------------------

resource "aws_kms_key" "this" {
  count = local.use_kms_cmk ? 1 : 0

  description             = "KMS key for Terraform state encryption - ${local.name_prefix}"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-terraform-state-key"
  })
}

resource "aws_kms_alias" "this" {
  count = local.use_kms_cmk ? 1 : 0

  name          = "alias/${local.name_prefix}-terraform-state"
  target_key_id = aws_kms_key.this[0].key_id
}

# -----------------------------------------------------------------------------
# S3 Bucket — State Storage
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "state" {
  bucket        = local.bucket_name
  force_destroy = var.force_destroy

  tags = merge(local.tags, {
    Name = local.bucket_name
  })
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = local.use_kms ? "aws:kms" : "AES256"
      kms_master_key_id = local.kms_key_id
    }
    bucket_key_enabled = local.use_kms
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enforce TLS-only access
resource "aws_s3_bucket_policy" "state" {
  bucket = aws_s3_bucket.state.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "EnforceTLS"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.state.arn,
          "${aws_s3_bucket.state.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}

# -----------------------------------------------------------------------------
# S3 Lifecycle — Expire old state versions
# -----------------------------------------------------------------------------

resource "aws_s3_bucket_lifecycle_configuration" "state" {
  count  = local.noncurrent_version_expiration_days > 0 ? 1 : 0
  bucket = aws_s3_bucket.state.id

  rule {
    id     = "expire-noncurrent-versions"
    status = "Enabled"

    noncurrent_version_expiration {
      noncurrent_days = local.noncurrent_version_expiration_days
    }
  }
}

# -----------------------------------------------------------------------------
# S3 Access Logging (Enterprise)
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "access_logs" {
  count = local.enable_access_logging ? 1 : 0

  bucket        = "${local.bucket_name}-access-logs"
  force_destroy = var.force_destroy

  tags = merge(local.tags, {
    Name = "${local.bucket_name}-access-logs"
  })
}

resource "aws_s3_bucket_public_access_block" "access_logs" {
  count  = local.enable_access_logging ? 1 : 0
  bucket = aws_s3_bucket.access_logs[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_logging" "state" {
  count  = local.enable_access_logging ? 1 : 0
  bucket = aws_s3_bucket.state.id

  target_bucket = aws_s3_bucket.access_logs[0].id
  target_prefix = "state-access-logs/"
}

# -----------------------------------------------------------------------------
# DynamoDB Table — State Locking
# -----------------------------------------------------------------------------

resource "aws_dynamodb_table" "locks" {
  name         = local.dynamodb_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  point_in_time_recovery {
    enabled = local.enable_dynamodb_pitr
  }

  deletion_protection_enabled = local.enable_deletion_protection

  tags = merge(local.tags, {
    Name = local.dynamodb_name
  })
}
