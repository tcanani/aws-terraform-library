# =============================================================================
# Kubernetes Tier Composition - Variables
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

variable "vpc_id" {
  description = "VPC ID for endpoints"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets for EKS cluster and node groups"
  type        = list(string)
}

# -----------------------------------------------------------------------------
# Tier Configuration
# -----------------------------------------------------------------------------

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
# Cluster Configuration
# -----------------------------------------------------------------------------

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.32"
}

variable "enabled" {
  description = "Whether to create any resources (overrides tier default)"
  type        = bool
  default     = null
}

variable "security_group_ids" {
  description = "Additional security group IDs for the EKS cluster"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Node Group Configuration
# -----------------------------------------------------------------------------

variable "node_group_count" {
  description = "Number of node groups to create (overrides tier default)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Fargate Configuration
# -----------------------------------------------------------------------------

variable "enable_fargate" {
  description = "Whether to create a Fargate profile (overrides tier default)"
  type        = bool
  default     = null
}

variable "fargate_selectors" {
  description = "Pod selectors for the Fargate profile"
  type = list(object({
    namespace = string
    labels    = optional(map(string))
  }))
  default = [{ namespace = "kube-system", labels = null }]
}

# -----------------------------------------------------------------------------
# Addons Configuration
# -----------------------------------------------------------------------------

variable "enable_addons" {
  description = "Whether to install EKS addons (overrides tier default)"
  type        = bool
  default     = null
}

variable "addons" {
  description = "Map of EKS addons to install (overrides tier default)"
  type = map(object({
    resolve_conflicts_on_create = optional(string, "OVERWRITE")
    resolve_conflicts_on_update = optional(string, "OVERWRITE")
    addon_version               = optional(string)
    service_account_role_arn    = optional(string)
    configuration_values        = optional(string)
  }))
  default = null
}

variable "ebs_csi_irsa" {
  description = "Create IRSA role for the ebs-csi-driver addon"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# VPC Endpoints Configuration
# -----------------------------------------------------------------------------

variable "enable_vpc_endpoints" {
  description = "Create VPC endpoints for EKS in private subnets (overrides tier default)"
  type        = bool
  default     = null
}

variable "endpoint_subnet_ids" {
  description = "Subnet IDs for VPC endpoints (defaults to subnet_ids if not provided)"
  type        = list(string)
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
