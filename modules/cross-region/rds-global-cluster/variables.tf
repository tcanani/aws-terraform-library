# =============================================================================
# RDS Global Cluster Module - Variables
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

variable "source_cluster_arn" {
  description = "ARN of the primary Aurora cluster to add to the global database"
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
# Global Cluster Configuration
# -----------------------------------------------------------------------------

variable "engine" {
  description = "Database engine: aurora-postgresql or aurora-mysql"
  type        = string
  default     = "aurora-postgresql"

  validation {
    condition     = contains(["aurora-postgresql", "aurora-mysql"], var.engine)
    error_message = "Engine must be aurora-postgresql or aurora-mysql"
  }
}

variable "engine_version" {
  description = "Database engine version"
  type        = string
  default     = null
}

variable "deletion_protection" {
  description = "Enable deletion protection for the global cluster"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Secondary Cluster Configuration
# -----------------------------------------------------------------------------

variable "destination_region" {
  description = "Region of the resources on the destination side. When null, they are created in the region of the provider, which is the same region as the source"
  type        = string
  default     = null
}

variable "create_secondary_cluster" {
  description = "Create a secondary cluster in another region"
  type        = bool
  default     = true
}

variable "secondary_cluster_vpc_security_group_ids" {
  description = "Security group IDs for the secondary cluster"
  type        = list(string)
  default     = []
}

variable "secondary_cluster_db_subnet_group_name" {
  description = "DB subnet group name for the secondary cluster"
  type        = string
  default     = null
}

variable "secondary_instance_class" {
  description = "Instance class for secondary cluster instances"
  type        = string
  default     = "db.r6g.large"
}

variable "secondary_instance_count" {
  description = "Number of instances in the secondary cluster"
  type        = number
  default     = 1
}

variable "secondary_kms_key_id" {
  description = "KMS key ARN for encrypting the secondary cluster"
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
