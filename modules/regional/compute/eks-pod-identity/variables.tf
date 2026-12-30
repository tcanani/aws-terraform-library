# =============================================================================
# EKS Pod Identity Module - Variables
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

variable "cluster_arn" {
  description = "ARN of the EKS cluster. The role trusts only this cluster"
  type        = string

  validation {
    condition     = can(regex("^arn:[^:]+:eks:[^:]+:[0-9]{12}:cluster/[^/*?]+$", var.cluster_arn))
    error_message = "cluster_arn must be a full EKS cluster ARN"
  }
}

variable "service_account_namespace" {
  description = "Kubernetes namespace of the ServiceAccount"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$", var.service_account_namespace))
    error_message = "service_account_namespace must be a single namespace name, without wildcards"
  }
}

variable "service_account_name" {
  description = "Kubernetes ServiceAccount that receives the role"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([-.a-z0-9]*[a-z0-9])?$", var.service_account_name))
    error_message = "service_account_name must be a single ServiceAccount name, without wildcards"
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

variable "permissions_boundary_arn" {
  description = "ARN of the permissions boundary policy to attach to the role"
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
