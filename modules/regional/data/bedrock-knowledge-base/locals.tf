# =============================================================================
# Bedrock Knowledge Base Module - Locals (Tier Resolution)
# =============================================================================

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}
locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      embedding_dimensions = 256
      chunking_strategy    = "FIXED_SIZE"
      max_tokens           = 300
      overlap_percentage   = 20
    }
    starter = {
      embedding_dimensions = 256
      chunking_strategy    = "FIXED_SIZE"
      max_tokens           = 300
      overlap_percentage   = 20
    }
    standard = {
      embedding_dimensions = 512
      chunking_strategy    = "FIXED_SIZE"
      max_tokens           = 500
      overlap_percentage   = 20
    }
    enterprise = {
      embedding_dimensions = 1024
      chunking_strategy    = "SEMANTIC"
      max_tokens           = 500
      overlap_percentage   = 20
    }
  }

  defaults = {
    embedding_dimensions = 256
    chunking_strategy    = "FIXED_SIZE"
    max_tokens           = 300
    overlap_percentage   = 20
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  embedding_dimensions = coalesce(var.embedding_dimensions, local.tier_config.embedding_dimensions)
  chunking_strategy    = coalesce(var.chunking_strategy, local.tier_config.chunking_strategy)
  max_tokens           = coalesce(var.max_tokens, local.tier_config.max_tokens)
  overlap_percentage   = coalesce(var.overlap_percentage, local.tier_config.overlap_percentage)

  # Embedding model
  embedding_model_id = coalesce(var.embedding_model_id, "amazon.titan-embed-text-v2:0")

  # IAM: create role if not provided
  create_role = var.create_role && var.role_arn == null
  role_arn    = local.create_role ? aws_iam_role.this[0].arn : var.role_arn

  # Data source naming
  data_source_name = coalesce(var.data_source_name, "${local.name_prefix}-s3")

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Vector Store
  # ---------------------------------------------------------------------------
  use_s3_vectors     = var.vector_store == "S3_VECTORS"
  vector_bucket_name = lower(replace("${local.name_prefix}-vectors", "_", "-"))

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "bedrock-knowledge-base"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
