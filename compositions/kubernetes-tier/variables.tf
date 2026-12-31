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
  default     = "1.36"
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
# API Endpoint Access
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
# Upgrade Policy
# -----------------------------------------------------------------------------

variable "support_type" {
  description = "Kubernetes version support policy: STANDARD (upgraded when standard support ends) or EXTENDED (kept, at extra cost). STANDARD needs a kubernetes_version still in standard support. When null, the setting is not managed"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Cluster Access
# -----------------------------------------------------------------------------

variable "authentication_mode" {
  description = "Cluster authentication mode: API, API_AND_CONFIG_MAP or CONFIG_MAP. When null, the setting is not managed"
  type        = string
  default     = null
}

variable "bootstrap_cluster_creator_admin_permissions" {
  description = "Whether the identity that creates the cluster becomes its administrator. Only applies at creation and requires authentication_mode"
  type        = bool
  default     = null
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
}

# -----------------------------------------------------------------------------
# Node Group Configuration
# -----------------------------------------------------------------------------

variable "node_group_count" {
  description = "Number of node groups to create (overrides tier default)"
  type        = number
  default     = null
}

variable "require_imdsv2" {
  description = "Whether to refuse IMDSv1 on the nodes. Changing it replaces running nodes"
  type        = bool
  default     = false
}

variable "imds_hop_limit" {
  description = "Network hops allowed for instance metadata responses (defaults to 1). Requires require_imdsv2"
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

variable "enable_network_policy" {
  description = "Whether the VPC CNI enforces Kubernetes network policies. Requires the vpc-cni addon"
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_network_policy || !local.enabled || local.enable_addons
    error_message = "enable_network_policy requires enable_addons, because the vpc-cni addon enforces it"
  }
}

variable "enable_pod_identity_agent" {
  description = "Whether to install the EKS Pod Identity agent, plus its VPC endpoint when endpoints are enabled"
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_pod_identity_agent || !local.enabled || local.enable_addons
    error_message = "enable_pod_identity_agent requires enable_addons, because the agent is an addon"
  }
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

variable "route_table_ids" {
  description = "Route tables of the private subnets. Without them, S3 traffic does not use the gateway endpoint"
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
