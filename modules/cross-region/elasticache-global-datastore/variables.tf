# =============================================================================
# ElastiCache Global Datastore Module - Variables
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

variable "primary_replication_group_id" {
  description = "ID of the primary ElastiCache replication group"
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
# Global Datastore Configuration
# -----------------------------------------------------------------------------

variable "suffix" {
  description = "Suffix for the global datastore name"
  type        = string
  default     = "global"
}

# -----------------------------------------------------------------------------
# Secondary Replication Group
# -----------------------------------------------------------------------------

variable "destination_region" {
  description = "Region of the resources on the destination side. When null, they are created in the region of the provider, which is the same region as the source"
  type        = string
  default     = null
}

variable "create_secondary" {
  description = "Create a secondary replication group in another region"
  type        = bool
  default     = true
}

variable "secondary_subnet_group_name" {
  description = "Subnet group name for the secondary replication group"
  type        = string
  default     = null
}

variable "secondary_security_group_ids" {
  description = "Security group IDs for the secondary replication group"
  type        = list(string)
  default     = []
}

variable "secondary_node_type" {
  description = "Node type for the secondary replication group"
  type        = string
  default     = null
}

variable "secondary_num_cache_clusters" {
  description = "Number of cache clusters in the secondary replication group"
  type        = number
  default     = 1
}

variable "secondary_kms_key_id" {
  description = "KMS key ARN for the secondary replication group"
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
