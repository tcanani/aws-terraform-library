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
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          ArnLike = {
            "aws:SourceArn" = "arn:aws:bedrock:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:knowledge-base/*"
          }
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
    Statement = concat([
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
      ],
      local.use_s3_vectors ? [
        {
          Sid    = "S3VectorsAccess"
          Effect = "Allow"
          Action = [
            "s3vectors:GetIndex",
            "s3vectors:PutVectors",
            "s3vectors:GetVectors",
            "s3vectors:DeleteVectors",
            "s3vectors:QueryVectors"
          ]
          Resource = [aws_s3vectors_index.this[0].index_arn]
        }
      ] : [],
      local.use_s3_vectors ? [] : [
        {
          Sid    = "OpenSearchServerlessAccess"
          Effect = "Allow"
          Action = [
            "aoss:APIAccessAll"
          ]
          Resource = [var.collection_arn]
        }
      ]
    )
  })
}

# -----------------------------------------------------------------------------
# Vector Store (S3 Vectors)
# -----------------------------------------------------------------------------

resource "aws_s3vectors_vector_bucket" "this" {
  count = local.use_s3_vectors ? 1 : 0

  vector_bucket_name = local.vector_bucket_name
  force_destroy      = var.environment != "production"

  tags = merge(local.tags, {
    Name = local.vector_bucket_name
  })
}

resource "aws_s3vectors_index" "this" {
  count = local.use_s3_vectors ? 1 : 0

  vector_bucket_name = aws_s3vectors_vector_bucket.this[0].vector_bucket_name
  index_name         = var.vector_index_name
  data_type          = "float32"
  dimension          = local.embedding_dimensions
  distance_metric    = "cosine"

  # Bedrock keeps the text of each chunk here, which is too long to filter by
  metadata_configuration {
    non_filterable_metadata_keys = ["AMAZON_BEDROCK_TEXT", "AMAZON_BEDROCK_METADATA"]
  }

  tags = local.tags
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
    type = var.vector_store

    dynamic "s3_vectors_configuration" {
      for_each = local.use_s3_vectors ? [1] : []
      content {
        index_arn = aws_s3vectors_index.this[0].index_arn
      }
    }

    dynamic "opensearch_serverless_configuration" {
      for_each = local.use_s3_vectors ? [] : [1]
      content {
        collection_arn    = var.collection_arn
        vector_index_name = var.vector_index_name

        field_mapping {
          vector_field   = var.vector_field
          text_field     = var.text_field
          metadata_field = var.metadata_field
        }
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
