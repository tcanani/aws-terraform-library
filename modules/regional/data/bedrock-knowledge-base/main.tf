# =============================================================================
# Bedrock Knowledge Base Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role (conditional)
# -----------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  count = local.create_role ? 1 : 0

  name = "${local.name_prefix}-bedrock-kb-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "bedrock.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-bedrock-kb-role"
  })
}

resource "aws_iam_role_policy" "this" {
  count = local.create_role ? 1 : 0

  name = "${local.name_prefix}-bedrock-kb-policy"
  role = aws_iam_role.this[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "BedrockInvokeModel"
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel"
        ]
        Resource = [
          "arn:aws:bedrock:${data.aws_region.current.region}::foundation-model/${local.embedding_model_id}"
        ]
      },
      {
        Sid    = "OpenSearchServerlessAccess"
        Effect = "Allow"
        Action = [
          "aoss:APIAccessAll"
        ]
        Resource = [
          var.collection_arn
        ]
      },
      {
        Sid    = "S3DataSourceAccess"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.s3_bucket_arn,
          "${var.s3_bucket_arn}/*"
        ]
      }
    ]
  })
}

# -----------------------------------------------------------------------------
# Knowledge Base
# -----------------------------------------------------------------------------

resource "aws_bedrockagent_knowledge_base" "this" {
  name     = local.name_prefix
  role_arn = local.role_arn

  knowledge_base_configuration {
    type = "VECTOR"

    vector_knowledge_base_configuration {
      embedding_model_arn = "arn:aws:bedrock:${data.aws_region.current.region}::foundation-model/${local.embedding_model_id}"

      embedding_model_configuration {
        bedrock_embedding_model_configuration {
          dimensions = local.embedding_dimensions
        }
      }
    }
  }

  storage_configuration {
    type = "OPENSEARCH_SERVERLESS"

    opensearch_serverless_configuration {
      collection_arn    = var.collection_arn
      vector_index_name = var.vector_index_name

      field_mapping {
        vector_field   = var.vector_field
        text_field     = var.text_field
        metadata_field = var.metadata_field
      }
    }
  }

  tags = merge(local.tags, {
    Name = local.name_prefix
  })

  depends_on = [
    aws_iam_role_policy.this,
  ]
}

# -----------------------------------------------------------------------------
# Data Source (S3)
# -----------------------------------------------------------------------------

resource "aws_bedrockagent_data_source" "this" {
  knowledge_base_id = aws_bedrockagent_knowledge_base.this.id
  name              = local.data_source_name

  data_source_configuration {
    type = "S3"

    s3_configuration {
      bucket_arn         = var.s3_bucket_arn
      inclusion_prefixes = length(var.s3_inclusion_prefixes) > 0 ? var.s3_inclusion_prefixes : null
    }
  }

  vector_ingestion_configuration {
    chunking_configuration {
      chunking_strategy = local.chunking_strategy

      dynamic "fixed_size_chunking_configuration" {
        for_each = local.chunking_strategy == "FIXED_SIZE" ? [1] : []
        content {
          max_tokens         = local.max_tokens
          overlap_percentage = local.overlap_percentage
        }
      }

      dynamic "semantic_chunking_configuration" {
        for_each = local.chunking_strategy == "SEMANTIC" ? [1] : []
        content {
          max_token                       = local.max_tokens
          buffer_size                     = var.semantic_chunking.buffer_size
          breakpoint_percentile_threshold = var.semantic_chunking.breakpoint_percentile_threshold
        }
      }

      dynamic "hierarchical_chunking_configuration" {
        for_each = local.chunking_strategy == "HIERARCHICAL" ? [1] : []
        content {
          overlap_tokens = var.hierarchical_chunking.overlap_tokens

          level_configuration {
            max_tokens = var.hierarchical_chunking.parent_max_tokens
          }

          level_configuration {
            max_tokens = var.hierarchical_chunking.child_max_tokens
          }
        }
      }
    }
  }
}
