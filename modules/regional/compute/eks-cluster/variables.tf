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
  default     = "1.32"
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
  description = "List of CIDR blocks that can access the EKS public API server endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"]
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
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
