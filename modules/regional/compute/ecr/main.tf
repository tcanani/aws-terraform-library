# =============================================================================
# ECR Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# ECR Repository
# -----------------------------------------------------------------------------

resource "aws_ecr_repository" "this" {
  name                 = local.repository_name
  image_tag_mutability = local.image_tag_mutability
  force_delete         = false

  image_scanning_configuration {
    scan_on_push = local.scan_on_push
  }

  encryption_configuration {
    encryption_type = local.encryption_type
    kms_key         = local.encryption_type == "KMS" ? var.kms_key_arn : null
  }

  tags = merge(local.tags, {
    Name = local.repository_name
  })
}

# -----------------------------------------------------------------------------
# Lifecycle Policy
# -----------------------------------------------------------------------------

resource "aws_ecr_lifecycle_policy" "this" {
  repository = aws_ecr_repository.this.name
  policy     = local.lifecycle_policy
}

# -----------------------------------------------------------------------------
# Repository Policy (Optional)
# -----------------------------------------------------------------------------

resource "aws_ecr_repository_policy" "this" {
  count = var.repository_policy != null ? 1 : 0

  repository = aws_ecr_repository.this.name
  policy     = var.repository_policy
}
