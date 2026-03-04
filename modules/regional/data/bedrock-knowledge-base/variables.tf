# =============================================================================
# Bedrock Knowledge Base Module - Variables
# =============================================================================

# -----------------------------------------------------------------------------
# Required Variables
# -----------------------------------------------------------------------------

variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name (dev/staging/production)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be one of: dev, staging, production"
  }
}

# -----------------------------------------------------------------------------
# Tier Configuration
# -----------------------------------------------------------------------------

variable "tier" {
  description = "Preset tier (basic/starter/standard/enterprise) or null for custom"
  type        = string
  default     = null

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Storage Configuration
# -----------------------------------------------------------------------------

variable "collection_arn" {
  description = "OpenSearch Serverless collection ARN for vector store"
  type        = string
}

variable "s3_bucket_arn" {
  description = "S3 bucket ARN for data source"
  type        = string
}

variable "s3_inclusion_prefixes" {
  description = "S3 key prefixes to include in the data source"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Embedding Configuration
# -----------------------------------------------------------------------------

variable "embedding_model_id" {
  description = "Foundation model ID for embeddings (e.g., amazon.titan-embed-text-v2:0)"
  type        = string
  default     = "amazon.titan-embed-text-v2:0"
}

variable "embedding_dimensions" {
  description = "Vector embedding dimensions (overrides tier default)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Chunking Configuration
# -----------------------------------------------------------------------------

variable "chunking_strategy" {
  description = "Chunking strategy: FIXED_SIZE, HIERARCHICAL, SEMANTIC, NONE (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.chunking_strategy == null || contains(["FIXED_SIZE", "HIERARCHICAL", "SEMANTIC", "NONE"], var.chunking_strategy)
    error_message = "chunking_strategy must be one of: FIXED_SIZE, HIERARCHICAL, SEMANTIC, NONE"
  }
}

variable "max_tokens" {
  description = "Maximum tokens per chunk for FIXED_SIZE strategy (overrides tier default)"
  type        = number
  default     = null
}

variable "overlap_percentage" {
  description = "Token overlap percentage between chunks (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.overlap_percentage == null || (var.overlap_percentage >= 0 && var.overlap_percentage <= 99)
    error_message = "overlap_percentage must be between 0 and 99"
  }
}

# -----------------------------------------------------------------------------
# OpenSearch Field Mapping
# -----------------------------------------------------------------------------

variable "vector_index_name" {
  description = "OpenSearch Serverless vector index name"
  type        = string
  default     = "bedrock-knowledge-base-index"
}

variable "vector_field" {
  description = "Field name for vector embeddings in OpenSearch index"
  type        = string
  default     = "bedrock-vector"
}

variable "text_field" {
  description = "Field name for text chunks in OpenSearch index"
  type        = string
  default     = "AMAZON_BEDROCK_TEXT_CHUNK"
}

variable "metadata_field" {
  description = "Field name for metadata in OpenSearch index"
  type        = string
  default     = "AMAZON_BEDROCK_METADATA"
}

# -----------------------------------------------------------------------------
# IAM Configuration
# -----------------------------------------------------------------------------

variable "create_role" {
  description = "Whether to create an IAM role for the knowledge base (set false to use existing)"
  type        = bool
  default     = true
}

variable "role_arn" {
  description = "Existing IAM role ARN for the knowledge base (when create_role = false)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Data Source Configuration
# -----------------------------------------------------------------------------

variable "data_source_name" {
  description = "Name for the S3 data source (defaults to name_prefix-s3)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
