# =============================================================================
# EKS Fargate Profile Module - Variables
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

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "subnet_ids" {
  description = "List of private subnet IDs for Fargate pods"
  type        = list(string)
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
# Fargate Profile Configuration
# -----------------------------------------------------------------------------

variable "enabled" {
  description = "Whether to create the Fargate profile (overrides tier default)"
  type        = bool
  default     = null
}

variable "profile_name" {
  description = "Name for the Fargate profile (auto-generated if null)"
  type        = string
  default     = null
}

variable "selectors" {
  description = "Pod selectors for the Fargate profile"
  type = list(object({
    namespace = string
    labels    = optional(map(string))
  }))
  default = [{ namespace = "default", labels = null }]
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
