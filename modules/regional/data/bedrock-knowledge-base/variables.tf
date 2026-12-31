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

variable "vector_store" {
  description = "Where the vectors are kept: S3_VECTORS (created by this module) or OPENSEARCH_SERVERLESS (an existing collection and index)"
  type        = string
  default     = "S3_VECTORS"

  validation {
    condition     = contains(["S3_VECTORS", "OPENSEARCH_SERVERLESS"], var.vector_store)
    error_message = "vector_store must be S3_VECTORS or OPENSEARCH_SERVERLESS"
  }
}

variable "collection_arn" {
  description = "OpenSearch Serverless collection ARN. Required with vector_store = OPENSEARCH_SERVERLESS, and only used by it"
  type        = string
  default     = null

  validation {
    condition     = (var.vector_store == "OPENSEARCH_SERVERLESS") == (var.collection_arn != null)
    error_message = "collection_arn goes together with vector_store = OPENSEARCH_SERVERLESS"
  }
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
  description = "Maximum tokens per chunk for the FIXED_SIZE and SEMANTIC strategies (overrides tier default)"
  type        = number
  default     = null
}

variable "semantic_chunking" {
  description = "Settings of the SEMANTIC strategy. The size of the chunks comes from max_tokens"
  type = object({
    buffer_size                     = optional(number, 1)
    breakpoint_percentile_threshold = optional(number, 95)
  })
  default = {}

  validation {
    condition     = contains([0, 1], var.semantic_chunking.buffer_size) && var.semantic_chunking.breakpoint_percentile_threshold >= 50 && var.semantic_chunking.breakpoint_percentile_threshold <= 99
    error_message = "buffer_size must be 0 or 1, and breakpoint_percentile_threshold between 50 and 99"
  }
}

variable "hierarchical_chunking" {
  description = "Settings of the HIERARCHICAL strategy"
  type = object({
    parent_max_tokens = optional(number, 1500)
    child_max_tokens  = optional(number, 300)
    overlap_tokens    = optional(number, 60)
  })
  default = {}

  validation {
    condition     = var.hierarchical_chunking.parent_max_tokens > var.hierarchical_chunking.child_max_tokens
    error_message = "parent_max_tokens must be greater than child_max_tokens"
  }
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
  description = "Vector index name. S3 Vectors: created by this module. OpenSearch Serverless: must already exist in the collection"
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
