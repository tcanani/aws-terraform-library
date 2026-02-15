# =============================================================================
# Config Rules Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# S3 Bucket for Config Delivery (optional)
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "config" {
  count = local.create_s3_bucket ? 1 : 0

  bucket        = local.bucket_name
  force_destroy = var.environment != "production"

  tags = merge(local.tags, {
    Name = local.bucket_name
  })
}

resource "aws_s3_bucket_versioning" "config" {
  count = local.create_s3_bucket ? 1 : 0

  bucket = aws_s3_bucket.config[0].id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "config" {
  count = local.create_s3_bucket ? 1 : 0

  bucket = aws_s3_bucket.config[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "config" {
  count = local.create_s3_bucket ? 1 : 0

  bucket = aws_s3_bucket.config[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "config" {
  count = local.create_s3_bucket ? 1 : 0

  bucket = aws_s3_bucket.config[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AWSConfigBucketPermissionsCheck"
        Effect    = "Allow"
        Principal = { Service = "config.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.config[0].arn
      },
      {
        Sid       = "AWSConfigBucketDelivery"
        Effect    = "Allow"
        Principal = { Service = "config.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.config[0].arn}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

# -----------------------------------------------------------------------------
# IAM Role for AWS Config
# -----------------------------------------------------------------------------

resource "aws_iam_role" "config" {
  count = var.create_iam_role ? 1 : 0

  name = "${local.name_prefix}-config-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "config.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "config" {
  count = var.create_iam_role ? 1 : 0

  role       = aws_iam_role.config[0].name
  policy_arn = "arn:${local.partition}:iam::aws:policy/service-role/AWS_ConfigRole"
}

resource "aws_iam_role_policy" "config_s3" {
  count = var.create_iam_role ? 1 : 0

  name = "${local.name_prefix}-config-s3-policy"
  role = aws_iam_role.config[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetBucketAcl",
        ]
        Resource = [
          "arn:${local.partition}:s3:::${local.resolved_bucket_name}",
          "arn:${local.partition}:s3:::${local.resolved_bucket_name}/*",
        ]
      }
    ]
  })
}

# -----------------------------------------------------------------------------
# Configuration Recorder
# -----------------------------------------------------------------------------

resource "aws_config_configuration_recorder" "this" {
  name     = "${local.name_prefix}-recorder"
  role_arn = local.iam_role_arn

  recording_group {
    all_supported                 = var.recording_all_supported
    include_global_resource_types = var.include_global_resource_types
  }
}

# -----------------------------------------------------------------------------
# Delivery Channel
# -----------------------------------------------------------------------------

resource "aws_config_delivery_channel" "this" {
  name           = "${local.name_prefix}-delivery"
  s3_bucket_name = local.resolved_bucket_name
  s3_key_prefix  = var.s3_key_prefix
  sns_topic_arn  = var.sns_topic_arn

  snapshot_delivery_properties {
    delivery_frequency = local.delivery_frequency
  }

  depends_on = [aws_config_configuration_recorder.this]
}

# -----------------------------------------------------------------------------
# Recorder Status
# -----------------------------------------------------------------------------

resource "aws_config_configuration_recorder_status" "this" {
  name       = aws_config_configuration_recorder.this.name
  is_enabled = true

  depends_on = [aws_config_delivery_channel.this]
}

# -----------------------------------------------------------------------------
# Config Rules (Account-Level)
# -----------------------------------------------------------------------------

resource "aws_config_config_rule" "this" {
  for_each = var.enable_organization_rules ? {} : local.rules_map

  name = each.value.name

  source {
    owner             = "AWS"
    source_identifier = each.value.source_identifier
  }

  input_parameters            = each.value.input_parameters
  maximum_execution_frequency = each.value.maximum_execution_frequency

  tags = local.tags

  depends_on = [aws_config_configuration_recorder_status.this]
}

# -----------------------------------------------------------------------------
# Organization Managed Rules
# -----------------------------------------------------------------------------

resource "aws_config_organization_managed_rule" "this" {
  for_each = var.enable_organization_rules ? local.rules_map : {}

  name            = each.value.name
  rule_identifier = each.value.source_identifier

  input_parameters            = each.value.input_parameters
  maximum_execution_frequency = each.value.maximum_execution_frequency

  depends_on = [aws_config_configuration_recorder_status.this]
}
