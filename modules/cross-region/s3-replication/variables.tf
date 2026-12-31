# =============================================================================
# S3 Cross-Region Replication Module - Variables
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

variable "source_bucket_arn" {
  description = "ARN of the source S3 bucket"
  type        = string
}

variable "source_bucket_id" {
  description = "ID/name of the source S3 bucket"
  type        = string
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
# Destination Bucket
# -----------------------------------------------------------------------------

variable "destination_region" {
  description = "Region of the resources on the destination side. When null, they are created in the region of the provider, which is the same region as the source"
  type        = string
  default     = null
}

variable "create_destination_bucket" {
  description = "Create a destination bucket (false to use existing)"
  type        = bool
  default     = true
}

variable "destination_bucket_arn" {
  description = "ARN of an existing destination bucket (when create_destination_bucket is false)"
  type        = string
  default     = null
}

variable "destination_bucket_name" {
  description = "Name for the destination bucket (auto-generated if null)"
  type        = string
  default     = null
}

variable "destination_kms_key_id" {
  description = "KMS key ARN for encrypting the destination bucket"
  type        = string
  default     = null
}

variable "destination_storage_class" {
  description = "Storage class for replicated objects"
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "REDUCED_REDUNDANCY", "STANDARD_IA", "ONEZONE_IA", "INTELLIGENT_TIERING", "GLACIER", "DEEP_ARCHIVE"], var.destination_storage_class)
    error_message = "Must be a valid S3 storage class"
  }
}

# -----------------------------------------------------------------------------
# Replication Configuration
# -----------------------------------------------------------------------------

variable "prefix_filter" {
  description = "S3 key prefix to filter replication (empty = all objects)"
  type        = string
  default     = ""
}

variable "replicate_delete_markers" {
  description = "Replicate delete markers to destination"
  type        = bool
  default     = true
}

variable "source_kms_key_id" {
  description = "KMS key ARN used to encrypt source objects (required if source uses KMS)"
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
