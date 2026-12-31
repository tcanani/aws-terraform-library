# =============================================================================
# CodePipeline Module - Variables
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
# Pipeline Configuration
# -----------------------------------------------------------------------------

variable "enabled" {
  description = "Enable the pipeline (overrides tier default)"
  type        = bool
  default     = null
}

variable "create_artifact_bucket" {
  description = "Create an S3 artifact bucket (overrides tier default)"
  type        = bool
  default     = null
}

variable "artifact_bucket_name" {
  description = "Existing S3 bucket name for artifacts (when create_artifact_bucket is false)"
  type        = string
  default     = null
}

variable "source_bucket_arns" {
  description = "ARNs of other S3 buckets that the pipeline reads, for S3 source actions"
  type        = list(string)
  default     = []
}

variable "passable_role_arns" {
  description = "ARNs of the ECS task and execution roles that the pipeline may pass when it deploys. When null, any role of the account, only to ECS tasks"
  type        = list(string)
  default     = null
}

variable "pipeline_type" {
  description = "Pipeline type V1 or V2 (overrides tier default)"
  type        = string
  default     = null
}

variable "execution_mode" {
  description = "Pipeline execution mode (overrides tier default)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Stages
# -----------------------------------------------------------------------------

variable "stages" {
  description = "Pipeline stages configuration"
  type = list(object({
    name = string
    actions = list(object({
      name             = string
      category         = string
      owner            = string
      provider         = string
      version          = string
      configuration    = map(string)
      input_artifacts  = optional(list(string), [])
      output_artifacts = optional(list(string), [])
      run_order        = optional(number, 1)
    }))
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Encryption & Connections
# -----------------------------------------------------------------------------

variable "kms_key_arn" {
  description = "KMS key ARN for artifact encryption"
  type        = string
  default     = null
}

variable "connection_arn" {
  description = "CodeStar connection ARN for GitHub/Bitbucket"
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
