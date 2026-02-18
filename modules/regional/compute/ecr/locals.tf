# =============================================================================
# ECR Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      image_tag_mutability = "MUTABLE"
      scan_on_push         = false
      encryption_type      = "AES256"
    }
    starter = {
      image_tag_mutability = "MUTABLE"
      scan_on_push         = false
      encryption_type      = "AES256"
    }
    standard = {
      image_tag_mutability = "IMMUTABLE"
      scan_on_push         = true
      encryption_type      = "AES256"
    }
    enterprise = {
      image_tag_mutability = "IMMUTABLE"
      scan_on_push         = true
      encryption_type      = "KMS"
    }
  }

  defaults = {
    image_tag_mutability = "MUTABLE"
    scan_on_push         = false
    encryption_type      = "AES256"
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  image_tag_mutability = coalesce(var.image_tag_mutability, local.tier_config.image_tag_mutability)
  scan_on_push         = coalesce(var.scan_on_push, local.tier_config.scan_on_push)
  encryption_type      = coalesce(var.encryption_type, local.tier_config.encryption_type)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix     = "${var.name}-${var.environment}"
  repository_name = local.name_prefix

  # ---------------------------------------------------------------------------
  # Lifecycle Policy
  # ---------------------------------------------------------------------------
  default_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep only the last ${var.max_image_count} images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = var.max_image_count
        }
        action = {
          type = "expire"
        }
      }
    ]
  })

  lifecycle_policy = coalesce(var.lifecycle_policy, local.default_lifecycle_policy)

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "ecr"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
