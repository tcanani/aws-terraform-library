# =============================================================================
# S3 Bucket Module - Variables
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
# Bucket Configuration
# -----------------------------------------------------------------------------

variable "bucket_suffix" {
  description = "Optional suffix for bucket name (bucket name will be: name-environment-suffix)"
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow bucket deletion even if not empty"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Versioning
# -----------------------------------------------------------------------------

variable "versioning_enabled" {
  description = "Enable versioning (overrides tier default)"
  type        = bool
  default     = null
}

variable "mfa_delete" {
  description = "Require MFA for object deletion"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "encryption_type" {
  description = "Encryption type: AES256 or aws:kms"
  type        = string
  default     = "AES256"

  validation {
    condition     = contains(["AES256", "aws:kms"], var.encryption_type)
    error_message = "Encryption type must be AES256 or aws:kms"
  }
}

variable "kms_key_id" {
  description = "KMS key ID for encryption (required if encryption_type is aws:kms)"
  type        = string
  default     = null
}

variable "bucket_key_enabled" {
  description = "Enable S3 Bucket Key for KMS encryption (reduces KMS costs)"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Access Control
# -----------------------------------------------------------------------------

variable "block_public_access" {
  description = "Block all public access to the bucket"
  type        = bool
  default     = true
}

variable "acl" {
  description = "Canned ACL (private, public-read, etc.) - only used if block_public_access is false"
  type        = string
  default     = "private"
}

variable "policy" {
  description = "Bucket policy JSON document"
  type        = string
  default     = null
}

variable "cors_rules" {
  description = "CORS rules for the bucket"
  type = list(object({
    allowed_headers = optional(list(string), ["*"])
    allowed_methods = list(string)
    allowed_origins = list(string)
    expose_headers  = optional(list(string), [])
    max_age_seconds = optional(number, 3000)
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Lifecycle Rules
# -----------------------------------------------------------------------------

variable "lifecycle_rules" {
  description = "Lifecycle rules for the bucket"
  type = list(object({
    id      = string
    enabled = optional(bool, true)
    prefix  = optional(string, "")
    tags    = optional(map(string), {})

    # Transitions
    transitions = optional(list(object({
      days          = number
      storage_class = string # STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, DEEP_ARCHIVE
    })), [])

    # Noncurrent version transitions
    noncurrent_version_transitions = optional(list(object({
      noncurrent_days = number
      storage_class   = string
    })), [])

    # Expiration
    expiration_days                        = optional(number)
    noncurrent_version_expiration_days     = optional(number)
    expired_object_delete_marker           = optional(bool, false)
    abort_incomplete_multipart_upload_days = optional(number)
  }))
  default = []
}

variable "intelligent_tiering_archive_enabled" {
  description = "Also move objects not read for 90 days to the archive tiers of Intelligent-Tiering. They then need a restore, which takes hours, before they can be read"
  type        = bool
  default     = false
}

variable "intelligent_tiering_enabled" {
  description = "Enable Intelligent-Tiering configuration (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

variable "access_logging_enabled" {
  description = "Enable access logging (overrides tier default)"
  type        = bool
  default     = null
}

variable "access_log_bucket" {
  description = "Target bucket for access logs"
  type        = string
  default     = null
}

variable "access_log_prefix" {
  description = "Prefix for access log objects"
  type        = string
  default     = "logs/"
}

# -----------------------------------------------------------------------------
# Replication
# -----------------------------------------------------------------------------

variable "replication_enabled" {
  description = "Enable cross-region replication (overrides tier default)"
  type        = bool
  default     = null
}

variable "replication_destination_bucket" {
  description = "Destination bucket ARN for replication"
  type        = string
  default     = null
}

variable "replication_role_arn" {
  description = "IAM role ARN for replication (if not provided, a role is created)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Object Lock (requires versioning)
# -----------------------------------------------------------------------------

variable "object_lock_enabled" {
  description = "Enable Object Lock (overrides tier default)"
  type        = bool
  default     = null
}

variable "object_lock_mode" {
  description = "Object Lock default retention mode (GOVERNANCE or COMPLIANCE)"
  type        = string
  default     = "GOVERNANCE"

  validation {
    condition     = contains(["GOVERNANCE", "COMPLIANCE"], var.object_lock_mode)
    error_message = "Object Lock mode must be GOVERNANCE or COMPLIANCE"
  }
}

variable "object_lock_days" {
  description = "Object Lock default retention days"
  type        = number
  default     = 30
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
