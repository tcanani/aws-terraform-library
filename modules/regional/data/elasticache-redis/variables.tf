# =============================================================================
# ElastiCache Redis Module - Variables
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

variable "subnet_ids" {
  description = "List of subnet IDs for the subnet group (typically data subnets)"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of security group IDs"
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
# Redis Configuration
# -----------------------------------------------------------------------------

variable "engine" {
  description = "Cache engine: redis or valkey. Valkey speaks the same protocol and costs less per node"
  type        = string
  default     = "redis"

  validation {
    condition     = contains(["redis", "valkey"], var.engine)
    error_message = "engine must be redis or valkey"
  }
}

variable "engine_version" {
  description = "Engine version (default: 7.1 for Redis, 8.2 for Valkey)"
  type        = string
  default     = null
}

variable "port" {
  description = "Redis port"
  type        = number
  default     = 6379
}

variable "node_type" {
  description = "Node type (overrides tier default)"
  type        = string
  default     = null
}

variable "num_cache_nodes" {
  description = "Number of cache nodes (for non-cluster mode, overrides tier default)"
  type        = number
  default     = null
}

variable "parameter_group_family" {
  description = "Parameter group family (default: the one of the engine version, such as redis7 or valkey8)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Cluster Mode
# -----------------------------------------------------------------------------

variable "cluster_mode_enabled" {
  description = "Enable cluster mode (overrides tier default)"
  type        = bool
  default     = null
}

variable "num_node_groups" {
  description = "Number of node groups (shards) for cluster mode"
  type        = number
  default     = null
}

variable "replicas_per_node_group" {
  description = "Number of replicas per node group for cluster mode"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# High Availability
# -----------------------------------------------------------------------------

variable "multi_az_enabled" {
  description = "Enable Multi-AZ (overrides tier default)"
  type        = bool
  default     = null
}

variable "automatic_failover_enabled" {
  description = "Enable automatic failover (requires multi-node)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Security
# -----------------------------------------------------------------------------

variable "at_rest_encryption_enabled" {
  description = "Enable encryption at rest"
  type        = bool
  default     = true
}

variable "transit_encryption_enabled" {
  description = "Enable encryption in transit"
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
  default     = null
}

variable "auth_token" {
  description = "Auth token for Redis AUTH (generated if transit encryption enabled and not provided)"
  type        = string
  default     = null
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Backup & Maintenance
# -----------------------------------------------------------------------------

variable "snapshot_retention_limit" {
  description = "Number of days to retain snapshots (overrides tier default)"
  type        = number
  default     = null
}

variable "snapshot_window" {
  description = "Daily time range for snapshots (e.g., 03:00-04:00)"
  type        = string
  default     = "03:00-04:00"
}

variable "maintenance_window" {
  description = "Weekly maintenance window (e.g., mon:04:00-mon:05:00)"
  type        = string
  default     = "mon:04:00-mon:05:00"
}

variable "final_snapshot_identifier" {
  description = "Final snapshot identifier on deletion"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Parameters
# -----------------------------------------------------------------------------

variable "parameters" {
  description = "List of Redis parameters"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
