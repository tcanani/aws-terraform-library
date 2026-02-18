# =============================================================================
# IRSA Module - Variables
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
# OIDC Configuration
# -----------------------------------------------------------------------------

variable "oidc_provider_arn" {
  description = "ARN of the OIDC provider from the EKS cluster"
  type        = string
}

variable "oidc_provider_url" {
  description = "URL of the OIDC provider without the https:// prefix"
  type        = string
}

# -----------------------------------------------------------------------------
# Service Account Configuration
# -----------------------------------------------------------------------------

variable "service_account_name" {
  description = "Kubernetes ServiceAccount name"
  type        = string
}

variable "service_account_namespace" {
  description = "Kubernetes namespace for the ServiceAccount"
  type        = string
  default     = "default"
}

# -----------------------------------------------------------------------------
# Policy Configuration
# -----------------------------------------------------------------------------

variable "managed_policy_arns" {
  description = "List of managed IAM policy ARNs to attach to the role"
  type        = list(string)
  default     = []
}

variable "inline_policies" {
  description = "Map of inline policy names to JSON policy documents"
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# Role Configuration
# -----------------------------------------------------------------------------

variable "max_session_duration" {
  description = "Maximum session duration in seconds (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.max_session_duration == null || (var.max_session_duration >= 3600 && var.max_session_duration <= 43200)
    error_message = "max_session_duration must be between 3600 and 43200 seconds"
  }
}

variable "force_detach_policies" {
  description = "Whether to force detach policies before destroying the role (overrides tier default)"
  type        = bool
  default     = null
}

variable "permissions_boundary_arn" {
  description = "ARN of the permissions boundary policy to attach to the role"
  type        = string
  default     = null
}

variable "additional_oidc_conditions" {
  description = "Additional conditions to add to the OIDC trust policy (key = condition key, value = condition value)"
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
