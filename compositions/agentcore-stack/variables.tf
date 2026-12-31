# =============================================================================
# AgentCore Stack Composition - Variables
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Variables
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

variable "tier" {
  description = "Preset tier (basic/starter/standard/enterprise) or null for custom"
  type        = string
  default     = "standard"

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Runtime Configuration
# -----------------------------------------------------------------------------

variable "artifact_type" {
  description = "Artifact type: container (ECR image) or code (S3 Python package)"
  type        = string
  default     = "container"

  validation {
    condition     = contains(["container", "code"], var.artifact_type)
    error_message = "artifact_type must be one of: container, code"
  }
}

variable "container_uri" {
  description = "ECR image URI (required when artifact_type = container)"
  type        = string
  default     = null
}

variable "code_s3_bucket" {
  description = "S3 bucket containing agent code (required when artifact_type = code)"
  type        = string
  default     = null
}

variable "code_s3_prefix" {
  description = "S3 prefix for agent code"
  type        = string
  default     = null
}

variable "code_runtime" {
  description = "Python runtime version for code artifact"
  type        = string
  default     = "PYTHON_3_12"
}

variable "code_entry_point" {
  description = "Entry point files for code artifact"
  type        = list(string)
  default     = ["main.py"]
}

variable "runtime_environment_variables" {
  description = "Additional environment variables for the runtime"
  type        = map(string)
  default     = {}
}

variable "vpc_subnet_ids" {
  description = "List of subnet IDs for VPC mode"
  type        = list(string)
  default     = []
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs for VPC mode"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Memory Configuration
# -----------------------------------------------------------------------------

variable "create_memory" {
  description = "Create memory component for context persistence"
  type        = bool
  default     = true
}

variable "memory_strategies" {
  description = "Custom memory strategies (empty = tier defaults)"
  type = map(object({
    type                  = string
    description           = optional(string)
    namespaces            = list(string)
    reflection_namespaces = optional(list(string))
    configuration = optional(object({
      type = string
      extraction = optional(object({
        model_id         = string
        append_to_prompt = string
      }))
      consolidation = optional(object({
        model_id         = string
        append_to_prompt = string
      }))
      reflection = optional(object({
        model_id         = string
        append_to_prompt = string
        namespaces       = list(string)
      }))
    }))
  }))
  default = {}
}

variable "memory_encryption_key_arn" {
  description = "KMS key ARN for memory encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Gateway Configuration
# -----------------------------------------------------------------------------

variable "create_gateway" {
  description = "Create gateway component for tool integration"
  type        = bool
  default     = false
}

variable "gateway_targets" {
  description = "Map of gateway targets"
  type = map(object({
    description           = optional(string)
    target_type           = string
    lambda_arn            = optional(string)
    tool_schema           = optional(string)
    mcp_server_url        = optional(string)
    mcp_server_secret_arn = optional(string)
    credential_provider = optional(object({
      type                    = string
      credential_provider_arn = string
      scopes                  = optional(list(string), [])
      api_key_header_name     = optional(string)
    }))
  }))
  default = {}
}

variable "gateway_interceptors" {
  description = "Lambda interceptor configurations for gateway (max 2)"
  type = list(object({
    lambda_arn          = string
    interception_points = list(string)
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Auth Configuration
# -----------------------------------------------------------------------------

variable "jwt_discovery_url" {
  description = "OIDC discovery URL (shared between runtime and gateway)"
  type        = string
  default     = null
}

variable "jwt_allowed_audience" {
  description = "List of allowed JWT audiences"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
