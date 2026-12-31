# =============================================================================
# EKS Cluster Module - Variables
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
# Cluster Configuration
# -----------------------------------------------------------------------------

variable "enabled" {
  description = "Whether to create the EKS cluster (overrides tier default)"
  type        = bool
  default     = null
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.36"
}

variable "subnet_ids" {
  description = "List of subnet IDs for the EKS cluster (required when enabled)"
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "Additional security group IDs for the EKS cluster"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Endpoint Configuration
# -----------------------------------------------------------------------------

variable "endpoint_public_access" {
  description = "Whether the EKS API server endpoint is publicly accessible (overrides tier default)"
  type        = bool
  default     = null
}

variable "endpoint_private_access" {
  description = "Whether the EKS API server endpoint is accessible from within the VPC (overrides tier default)"
  type        = bool
  default     = null
}

variable "public_access_cidrs" {
  description = "List of CIDR blocks that can access the EKS public API server endpoint. Required when the public endpoint is on: use [\"0.0.0.0/0\"] to open it to the internet on purpose"
  type        = list(string)
  default     = null

  validation {
    condition     = var.public_access_cidrs == null || try(length(var.public_access_cidrs) > 0, false)
    error_message = "public_access_cidrs cannot be empty, because AWS reads that as 0.0.0.0/0. Use endpoint_public_access = false to close the endpoint"
  }
}

# -----------------------------------------------------------------------------
# Logging Configuration
# -----------------------------------------------------------------------------

variable "enabled_cluster_log_types" {
  description = "List of EKS control plane log types to enable (overrides tier default)"
  type        = list(string)
  default     = null

  validation {
    condition = var.enabled_cluster_log_types == null || alltrue([
      for lt in coalesce(var.enabled_cluster_log_types, []) : contains(
        ["api", "audit", "authenticator", "controllerManager", "scheduler"], lt
      )
    ])
    error_message = "enabled_cluster_log_types must contain only: api, audit, authenticator, controllerManager, scheduler"
  }
}

variable "log_retention_days" {
  description = "CloudWatch log group retention in days for EKS control plane logs"
  type        = number
  default     = 30
}

# -----------------------------------------------------------------------------
# Security Configuration
# -----------------------------------------------------------------------------

variable "enable_secrets_encryption" {
  description = "Whether to enable envelope encryption for Kubernetes secrets (overrides tier default)"
  type        = bool
  default     = null
}

variable "kms_key_arn" {
  description = "ARN of the KMS key for secrets encryption (auto-created if null and encryption enabled)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# OIDC Configuration
# -----------------------------------------------------------------------------

variable "enable_oidc" {
  description = "Whether to create an OIDC provider for IRSA (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Upgrade Policy
# -----------------------------------------------------------------------------

variable "support_type" {
  description = "Kubernetes version support policy: STANDARD (upgraded when standard support ends) or EXTENDED (kept, at extra cost). STANDARD needs a kubernetes_version still in standard support. When null, the setting is not managed"
  type        = string
  default     = null

  validation {
    condition     = var.support_type == null || contains(["STANDARD", "EXTENDED"], var.support_type)
    error_message = "support_type must be one of: STANDARD, EXTENDED"
  }
}

# -----------------------------------------------------------------------------
# Cluster Access
# -----------------------------------------------------------------------------

variable "authentication_mode" {
  description = "Cluster authentication mode: API, API_AND_CONFIG_MAP or CONFIG_MAP. When null, the setting is not managed"
  type        = string
  default     = null

  validation {
    condition     = var.authentication_mode == null || contains(["API", "API_AND_CONFIG_MAP", "CONFIG_MAP"], var.authentication_mode)
    error_message = "authentication_mode must be one of: API, API_AND_CONFIG_MAP, CONFIG_MAP"
  }
}

variable "bootstrap_cluster_creator_admin_permissions" {
  description = "Whether the identity that creates the cluster becomes its administrator. Only applies at creation and requires authentication_mode"
  type        = bool
  default     = null

  validation {
    condition     = var.bootstrap_cluster_creator_admin_permissions == null || var.authentication_mode != null
    error_message = "bootstrap_cluster_creator_admin_permissions has no effect unless authentication_mode is set"
  }
}

variable "access_entries" {
  description = "Map of IAM principals allowed into the cluster. Each policy needs either namespaces or cluster_wide = true. Requires authentication_mode API or API_AND_CONFIG_MAP"
  type = map(object({
    principal_arn     = string
    type              = optional(string, "STANDARD")
    kubernetes_groups = optional(list(string))
    policy_associations = optional(map(object({
      policy_arn   = string
      namespaces   = optional(list(string), [])
      cluster_wide = optional(bool, false)
    })), {})
  }))
  default = {}

  validation {
    condition     = length(var.access_entries) == 0 || contains(["API", "API_AND_CONFIG_MAP"], coalesce(var.authentication_mode, "CONFIG_MAP"))
    error_message = "access_entries require authentication_mode API or API_AND_CONFIG_MAP"
  }

  validation {
    condition = alltrue(flatten([
      for entry in values(var.access_entries) : [
        for policy in values(entry.policy_associations) : policy.cluster_wide != (length(policy.namespaces) > 0)
      ]
    ]))
    error_message = "Each access policy must set either namespaces or cluster_wide = true, not both"
  }

  validation {
    condition     = length(distinct([for entry in values(var.access_entries) : entry.principal_arn])) == length(var.access_entries)
    error_message = "Each principal_arn can have only one access entry"
  }

  validation {
    condition = alltrue([
      for entry in values(var.access_entries) :
      length(distinct([for policy in values(entry.policy_associations) : policy.policy_arn])) == length(entry.policy_associations)
    ])
    error_message = "Each policy_arn can appear only once per access entry. List all its namespaces in one association"
  }

  validation {
    condition = alltrue([
      for entry in values(var.access_entries) :
      !contains(["EC2_LINUX", "EC2_WINDOWS"], entry.type) || (length(entry.policy_associations) == 0 && length(coalesce(entry.kubernetes_groups, [])) == 0)
    ])
    error_message = "EC2_LINUX and EC2_WINDOWS access entries cannot have policies or Kubernetes groups"
  }

  validation {
    condition = alltrue(flatten([
      for entry in values(var.access_entries) : [
        for group in coalesce(entry.kubernetes_groups, []) : !can(regex("^(system|eks|aws|amazon|iam):", group))
      ]
    ]))
    error_message = "Kubernetes groups cannot start with system:, eks:, aws:, amazon: or iam:"
  }
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
