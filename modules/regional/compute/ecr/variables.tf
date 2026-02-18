# =============================================================================
# ECR Module - Variables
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
# Repository Configuration
# -----------------------------------------------------------------------------

variable "image_tag_mutability" {
  description = "Image tag mutability: MUTABLE or IMMUTABLE (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.image_tag_mutability == null || contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be one of: MUTABLE, IMMUTABLE"
  }
}

variable "scan_on_push" {
  description = "Enable image scanning on push (overrides tier default)"
  type        = bool
  default     = null
}

variable "encryption_type" {
  description = "Encryption type: AES256 or KMS (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.encryption_type == null || contains(["AES256", "KMS"], var.encryption_type)
    error_message = "encryption_type must be one of: AES256, KMS"
  }
}

variable "kms_key_arn" {
  description = "KMS key ARN for repository encryption (required when encryption_type is KMS)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Lifecycle Policy
# -----------------------------------------------------------------------------

variable "lifecycle_policy" {
  description = "Custom lifecycle policy JSON (auto-generated if not provided)"
  type        = string
  default     = null
}

variable "max_image_count" {
  description = "Maximum number of images to retain in lifecycle policy"
  type        = number
  default     = 30

  validation {
    condition     = var.max_image_count >= 1
    error_message = "max_image_count must be at least 1"
  }
}

# -----------------------------------------------------------------------------
# Repository Policy
# -----------------------------------------------------------------------------

variable "repository_policy" {
  description = "Repository policy JSON for cross-account access (optional)"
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
