# =============================================================================
# S3 Cross-Region Replication Module - Main
# =============================================================================

data "aws_caller_identity" "current" {}

# -----------------------------------------------------------------------------
# Destination Bucket
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "destination" {
  count  = var.create_destination_bucket ? 1 : 0
  region = var.destination_region

  bucket = local.dest_bucket_name

  tags = merge(local.tags, {
    Name = local.dest_bucket_name
    Role = "replication-destination"
  })
}

resource "aws_s3_bucket_versioning" "destination" {
  count  = var.create_destination_bucket ? 1 : 0
  region = var.destination_region

  bucket = aws_s3_bucket.destination[0].id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "destination" {
  count  = var.create_destination_bucket ? 1 : 0
  region = var.destination_region

  bucket = aws_s3_bucket.destination[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = var.destination_kms_key_id != null ? "aws:kms" : "AES256"
      kms_master_key_id = var.destination_kms_key_id
    }
    bucket_key_enabled = var.destination_kms_key_id != null
  }
}

resource "aws_s3_bucket_public_access_block" "destination" {
  count  = var.create_destination_bucket ? 1 : 0
  region = var.destination_region

  bucket = aws_s3_bucket.destination[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# -----------------------------------------------------------------------------
# IAM Role for Replication
# -----------------------------------------------------------------------------

resource "aws_iam_role" "replication" {
  name = "${var.name}-${var.environment}-s3-replication"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "s3.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_role_policy" "replication" {
  name = "${var.name}-${var.environment}-s3-replication"
  role = aws_iam_role.replication.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Effect = "Allow"
          Action = [
            "s3:GetReplicationConfiguration",
            "s3:ListBucket",
          ]
          Resource = var.source_bucket_arn
        },
        {
          Effect = "Allow"
          Action = [
            "s3:GetObjectVersionForReplication",
            "s3:GetObjectVersionAcl",
            "s3:GetObjectVersionTagging",
          ]
          Resource = "${var.source_bucket_arn}/*"
        },
        {
          Effect = "Allow"
          Action = [
            "s3:ReplicateObject",
            "s3:ReplicateDelete",
            "s3:ReplicateTags",
          ]
          Resource = "${local.dest_bucket_arn}/*"
        },
      ],
      # KMS permissions for source
      var.source_kms_key_id != null ? [
        {
          Effect = "Allow"
          Action = [
            "kms:Decrypt",
          ]
          Resource = var.source_kms_key_id
        }
      ] : [],
      # KMS permissions for destination
      var.destination_kms_key_id != null ? [
        {
          Effect = "Allow"
          Action = [
            "kms:Encrypt",
          ]
          Resource = var.destination_kms_key_id
        }
      ] : []
    )
  })
}

# -----------------------------------------------------------------------------
# Replication Configuration
# -----------------------------------------------------------------------------

resource "aws_s3_bucket_replication_configuration" "this" {
  bucket = var.source_bucket_id
  role   = aws_iam_role.replication.arn

  rule {
    id     = "cross-region-replication"
    status = "Enabled"

    dynamic "filter" {
      for_each = var.prefix_filter != "" ? [1] : []
      content {
        prefix = var.prefix_filter
      }
    }

    dynamic "filter" {
      for_each = var.prefix_filter == "" ? [1] : []
      content {}
    }

    destination {
      bucket        = local.dest_bucket_arn
      storage_class = var.destination_storage_class

      dynamic "encryption_configuration" {
        for_each = var.destination_kms_key_id != null ? [1] : []
        content {
          replica_kms_key_id = var.destination_kms_key_id
        }
      }
    }

    dynamic "source_selection_criteria" {
      for_each = var.source_kms_key_id != null || var.destination_kms_key_id != null ? [1] : []
      content {
        sse_kms_encrypted_objects {
          status = "Enabled"
        }
      }
    }

    delete_marker_replication {
      status = var.replicate_delete_markers ? "Enabled" : "Disabled"
    }
  }

  depends_on = [aws_s3_bucket_versioning.destination]
}

# Without this, a copy that should survive the loss of a region would silently
# stay in the same region as the source.
data "aws_region" "current" {}

check "destination_is_another_region" {
  assert {
    condition     = !var.create_destination_bucket || coalesce(var.destination_region, data.aws_region.current.region) != data.aws_region.current.region
    error_message = "The destination is in the same region as the source. Set destination_region."
  }
}
