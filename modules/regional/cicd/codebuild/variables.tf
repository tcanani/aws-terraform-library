# =============================================================================
# CodeBuild Module - Variables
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
# Source Configuration
# -----------------------------------------------------------------------------

variable "source_type" {
  description = "Source type (CODEPIPELINE, CODECOMMIT, GITHUB, S3, etc.)"
  type        = string
  default     = "CODEPIPELINE"
}

variable "source_location" {
  description = "Source repository location/URL"
  type        = string
  default     = null
}

variable "buildspec" {
  description = "Buildspec content or file path"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Build Configuration
# -----------------------------------------------------------------------------

variable "build_image" {
  description = "Docker image for the build environment"
  type        = string
  default     = "aws/codebuild/amazonlinux-x86_64-standard:6.0"
}

variable "build_compute_type" {
  description = "Compute type for the build environment (overrides tier default)"
  type        = string
  default     = null
}

variable "build_timeout" {
  description = "Build timeout in minutes (overrides tier default)"
  type        = number
  default     = null
}

variable "queued_timeout" {
  description = "Queued timeout in minutes (overrides tier default)"
  type        = number
  default     = null
}

variable "privileged_mode" {
  description = "Enable privileged mode for Docker builds (overrides tier default)"
  type        = bool
  default     = null
}

variable "concurrent_build_limit" {
  description = "Maximum number of concurrent builds (overrides tier default)"
  type        = number
  default     = null
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days (overrides tier default)"
  type        = number
  default     = null
}

variable "environment_variables" {
  description = "Build environment variables"
  type = list(object({
    name  = string
    value = string
    type  = string
  }))
  default = []
}

# -----------------------------------------------------------------------------
# VPC Configuration
# -----------------------------------------------------------------------------

variable "vpc_config" {
  description = "VPC configuration for private builds"
  type = object({
    vpc_id             = string
    subnets            = list(string)
    security_group_ids = list(string)
  })
  default = null
}

# -----------------------------------------------------------------------------
# Cache Configuration
# -----------------------------------------------------------------------------

variable "cache_type" {
  description = "Cache type (NO_CACHE, S3, LOCAL)"
  type        = string
  default     = "NO_CACHE"
}

variable "cache_location" {
  description = "S3 bucket for cache (when cache_type is S3)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Encryption & Storage
# -----------------------------------------------------------------------------

variable "kms_key_arn" {
  description = "KMS key ARN for encryption"
  type        = string
  default     = null
}

variable "s3_logs_bucket" {
  description = "S3 bucket for build logs"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Artifact Configuration
# -----------------------------------------------------------------------------

variable "artifact_type" {
  description = "Artifact type (CODEPIPELINE, S3, NO_ARTIFACTS)"
  type        = string
  default     = "CODEPIPELINE"
}

variable "bucket_arns" {
  description = "ARNs of the S3 buckets that the builds may read and write. With CodePipeline, pass its artifact bucket"
  type        = list(string)
  default     = []
}

variable "artifact_location" {
  description = "S3 bucket for artifacts (when artifact_type is S3)"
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
