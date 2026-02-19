# =============================================================================
# Data Tier Composition - Variables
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
  description = "VPC ID"
  type        = string
}

variable "data_subnet_ids" {
  description = "Data subnet IDs for database and cache"
  type        = list(string)
}

variable "database_security_group_id" {
  description = "Security group ID for database"
  type        = string
}

# -----------------------------------------------------------------------------
# Tier Configuration
# -----------------------------------------------------------------------------

variable "tier" {
  description = "Preset tier (starter/standard/enterprise) or null for custom"
  type        = string
  default     = "standard"

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Database Configuration
# -----------------------------------------------------------------------------

variable "create_database" {
  description = "Create RDS Aurora database"
  type        = bool
  default     = true
}

variable "database_engine" {
  description = "Database engine: aurora-postgresql or aurora-mysql"
  type        = string
  default     = "aurora-postgresql"

  validation {
    condition     = contains(["aurora-postgresql", "aurora-mysql"], var.database_engine)
    error_message = "Database engine must be aurora-postgresql or aurora-mysql"
  }
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "app"
}

variable "database_master_username" {
  description = "Database master username"
  type        = string
  default     = "dbadmin"
}

variable "database_master_password" {
  description = "Database master password (generated if not provided)"
  type        = string
  default     = null
  sensitive   = true
}

variable "database_instance_class" {
  description = "Database instance class (overrides tier default)"
  type        = string
  default     = null
}

variable "database_instance_count" {
  description = "Number of database instances (overrides tier default)"
  type        = number
  default     = null
}

variable "database_serverless" {
  description = "Use Aurora Serverless v2 (overrides tier default)"
  type        = bool
  default     = null
}

variable "database_deletion_protection" {
  description = "Enable database deletion protection"
  type        = bool
  default     = null
}

variable "database_kms_key_id" {
  description = "KMS key ID for database encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Cache Configuration
# -----------------------------------------------------------------------------

variable "create_cache" {
  description = "Create ElastiCache Redis"
  type        = bool
  default     = true
}

variable "cache_security_group_id" {
  description = "Security group ID for cache"
  type        = string
  default     = null
}

variable "cache_node_type" {
  description = "Cache node type (overrides tier default)"
  type        = string
  default     = null
}

variable "cache_cluster_mode" {
  description = "Enable cache cluster mode (overrides tier default)"
  type        = bool
  default     = null
}

variable "cache_kms_key_id" {
  description = "KMS key ID for cache encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Secrets Configuration
# -----------------------------------------------------------------------------

variable "create_secrets" {
  description = "Create Secrets Manager secrets for credentials"
  type        = bool
  default     = true
}

variable "secrets_kms_key_id" {
  description = "KMS key ID for secrets encryption"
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
