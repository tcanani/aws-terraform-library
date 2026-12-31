# =============================================================================
# EKS Node Group Module - Variables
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
  description = "List of subnet IDs for the node group"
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
# Node Group Configuration
# -----------------------------------------------------------------------------

variable "node_group_name" {
  description = "Name for the node group (auto-generated if null)"
  type        = string
  default     = null
}

variable "instance_types" {
  description = "List of EC2 instance types for the node group (overrides tier default)"
  type        = list(string)
  default     = null
}

variable "desired_size" {
  description = "Desired number of nodes (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.desired_size == null || var.desired_size >= 1
    error_message = "desired_size must be >= 1"
  }
}

variable "min_size" {
  description = "Minimum number of nodes (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.min_size == null || var.min_size >= 1
    error_message = "min_size must be >= 1"
  }
}

variable "max_size" {
  description = "Maximum number of nodes (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.max_size == null || var.max_size >= 1
    error_message = "max_size must be >= 1"
  }
}

variable "disk_size" {
  description = "Disk size in GB for each node (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.disk_size == null || var.disk_size >= 20
    error_message = "disk_size must be >= 20 GB"
  }
}

variable "capacity_type" {
  description = "Capacity type for nodes: ON_DEMAND or SPOT (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.capacity_type == null || contains(["ON_DEMAND", "SPOT"], var.capacity_type)
    error_message = "capacity_type must be one of: ON_DEMAND, SPOT"
  }
}

variable "ami_type" {
  description = "AMI type for the nodes (overrides tier default)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Kubernetes Configuration
# -----------------------------------------------------------------------------

variable "kubernetes_labels" {
  description = "Labels applied to Kubernetes nodes"
  type        = map(string)
  default     = {}
}

variable "kubernetes_taints" {
  description = "Taints applied to Kubernetes nodes"
  type = list(object({
    key    = string
    value  = string
    effect = string
  }))
  default = []
}

# -----------------------------------------------------------------------------
# SSH Configuration
# -----------------------------------------------------------------------------

variable "ssh_key_name" {
  description = "EC2 key pair name for SSH access to nodes (optional)"
  type        = string
  default     = null
}

variable "source_security_group_ids" {
  description = "Security group IDs allowed SSH access to nodes"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Update Configuration
# -----------------------------------------------------------------------------

variable "max_unavailable" {
  description = "Maximum number of unavailable nodes during update"
  type        = number
  default     = 1

  validation {
    condition     = var.max_unavailable >= 1
    error_message = "max_unavailable must be >= 1"
  }
}

# -----------------------------------------------------------------------------
# Instance Metadata
# -----------------------------------------------------------------------------

variable "require_imdsv2" {
  description = "Whether to refuse IMDSv1 on the nodes. Changing it replaces running nodes"
  type        = bool
  default     = false
}

variable "imds_hop_limit" {
  description = "Network hops allowed for instance metadata responses. The default of 1 keeps pods away from the node credentials. Requires require_imdsv2"
  type        = number
  default     = null

  validation {
    condition     = var.imds_hop_limit == null || (var.require_imdsv2 && try(var.imds_hop_limit >= 1 && var.imds_hop_limit <= 64, false))
    error_message = "imds_hop_limit must be between 1 and 64, and requires require_imdsv2 = true"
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
