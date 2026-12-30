# =============================================================================
# EKS Addons Module - Variables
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
# Addons Configuration
# -----------------------------------------------------------------------------

variable "addons" {
  description = "Map of EKS addons to install. When null, uses tier defaults. Keys are addon names."
  type = map(object({
    resolve_conflicts_on_create = optional(string, "OVERWRITE")
    resolve_conflicts_on_update = optional(string, "OVERWRITE")
    addon_version               = optional(string)
    service_account_role_arn    = optional(string)
    configuration_values        = optional(string)
  }))
  default = null
}

variable "service_account_role_arns" {
  description = "Map of addon names to IAM role ARNs. Unlike addons, it also works with the tier addons. A role set in addons wins"
  type        = map(string)
  default     = {}
}

variable "kubernetes_version" {
  description = "Kubernetes version for addon compatibility"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Security Configuration
# -----------------------------------------------------------------------------

variable "enable_network_policy" {
  description = "Whether the VPC CNI enforces Kubernetes network policies. Requires the vpc-cni addon"
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_network_policy || contains(keys(local.base_addons), "vpc-cni")
    error_message = "enable_network_policy requires the vpc-cni addon, which is not in the addon list"
  }
}

variable "enable_pod_identity_agent" {
  description = "Whether to install the EKS Pod Identity agent along with the other addons"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
