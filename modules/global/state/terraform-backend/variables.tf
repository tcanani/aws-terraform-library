# =============================================================================
# Terraform Backend Module - Variables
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
  description = "Preset tier (starter/standard/enterprise) or null for custom"
  type        = string
  default     = null

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# S3 Configuration
# -----------------------------------------------------------------------------

variable "bucket_name" {
  description = "Custom S3 bucket name. If null, auto-generated as {name}-{environment}-terraform-state-{account_id}"
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow S3 bucket destruction even with state files inside (use with caution)"
  type        = bool
  default     = false
}

variable "encryption_type" {
  description = "S3 encryption: SSE-S3 (free), SSE-KMS-MANAGED (AWS managed key), SSE-KMS-CMK (dedicated key)"
  type        = string
  default     = null

  validation {
    condition     = var.encryption_type == null || contains(["SSE-S3", "SSE-KMS-MANAGED", "SSE-KMS-CMK"], var.encryption_type)
    error_message = "Encryption type must be one of: SSE-S3, SSE-KMS-MANAGED, SSE-KMS-CMK"
  }
}

variable "enable_access_logging" {
  description = "Enable S3 access logging to a separate bucket"
  type        = bool
  default     = null
}

variable "noncurrent_version_expiration_days" {
  description = "Days to retain noncurrent state file versions (0 to disable lifecycle rule)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# DynamoDB Configuration
# -----------------------------------------------------------------------------

variable "dynamodb_table_name" {
  description = "Custom DynamoDB table name. If null, auto-generated as {name}-{environment}-terraform-locks"
  type        = string
  default     = null
}

variable "enable_dynamodb_pitr" {
  description = "Enable DynamoDB point-in-time recovery"
  type        = bool
  default     = null
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection on DynamoDB table"
  type        = bool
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
