# =============================================================================
# RDS Aurora Module - Variables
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
  description = "List of subnet IDs for the DB subnet group (typically data subnets)"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of security group IDs for the cluster"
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
# Engine Configuration
# -----------------------------------------------------------------------------

variable "engine" {
  description = "Database engine: aurora-postgresql or aurora-mysql"
  type        = string
  default     = "aurora-postgresql"

  validation {
    condition     = contains(["aurora-postgresql", "aurora-mysql"], var.engine)
    error_message = "engine must be aurora-postgresql or aurora-mysql"
  }
}

variable "engine_version" {
  description = "Database engine version (uses latest if not specified)"
  type        = string
  default     = null
}

variable "engine_mode" {
  description = "Engine mode: provisioned or serverless (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.engine_mode == null || contains(["provisioned", "serverless"], var.engine_mode)
    error_message = "engine_mode must be provisioned or serverless"
  }
}

# -----------------------------------------------------------------------------
# Serverless v2 Configuration
# -----------------------------------------------------------------------------

variable "serverless_min_capacity" {
  description = "Minimum ACU capacity for serverless v2 (0.5-128)"
  type        = number
  default     = null

  validation {
    condition     = var.serverless_min_capacity == null || (var.serverless_min_capacity >= 0.5 && var.serverless_min_capacity <= 128)
    error_message = "serverless_min_capacity must be between 0.5 and 128"
  }
}

variable "serverless_max_capacity" {
  description = "Maximum ACU capacity for serverless v2 (0.5-128)"
  type        = number
  default     = null

  validation {
    condition     = var.serverless_max_capacity == null || (var.serverless_max_capacity >= 0.5 && var.serverless_max_capacity <= 128)
    error_message = "serverless_max_capacity must be between 0.5 and 128"
  }
}

# -----------------------------------------------------------------------------
# Provisioned Configuration
# -----------------------------------------------------------------------------

variable "instance_class" {
  description = "Instance class for provisioned mode (overrides tier default)"
  type        = string
  default     = null
}

variable "instance_count" {
  description = "Number of instances for provisioned mode (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.instance_count == null || var.instance_count >= 1
    error_message = "instance_count must be at least 1"
  }
}

# -----------------------------------------------------------------------------
# Database Configuration
# -----------------------------------------------------------------------------

variable "database_name" {
  description = "Name of the default database"
  type        = string
  default     = null
}

variable "master_username" {
  description = "Master username"
  type        = string
  default     = "dbadmin"
}

variable "manage_master_user_password" {
  description = "Let RDS create, store and rotate the master password in Secrets Manager, out of the Terraform state. Ignored when master_password is set"
  type        = bool
  default     = true
}

variable "master_user_secret_kms_key_id" {
  description = "KMS key for the secret RDS manages (default: the AWS key of Secrets Manager)"
  type        = string
  default     = null
}

variable "master_password" {
  description = "Master password. It is kept in the Terraform state. When null, RDS manages it, or one is generated if manage_master_user_password is false"
  type        = string
  default     = null
  sensitive   = true
}

variable "port" {
  description = "Database port"
  type        = number
  default     = null
}

variable "iam_database_authentication_enabled" {
  description = "Enable IAM database authentication"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# High Availability
# -----------------------------------------------------------------------------

variable "multi_az" {
  description = "Enable Multi-AZ deployment (overrides tier default)"
  type        = bool
  default     = null
}

variable "availability_zones" {
  description = "List of availability zones (auto-selected if not specified)"
  type        = list(string)
  default     = null
}

# -----------------------------------------------------------------------------
# Backup & Recovery
# -----------------------------------------------------------------------------

variable "backup_retention_period" {
  description = "Backup retention period in days (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.backup_retention_period == null || (var.backup_retention_period >= 1 && var.backup_retention_period <= 35)
    error_message = "backup_retention_period must be between 1 and 35"
  }
}

variable "preferred_backup_window" {
  description = "Preferred backup window (e.g., 03:00-04:00)"
  type        = string
  default     = "03:00-04:00"
}

variable "preferred_maintenance_window" {
  description = "Preferred maintenance window (e.g., Mon:04:00-Mon:05:00)"
  type        = string
  default     = "Mon:04:00-Mon:05:00"
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on deletion"
  type        = bool
  default     = false
}

variable "final_snapshot_identifier" {
  description = "Final snapshot identifier (auto-generated if not provided)"
  type        = string
  default     = null
}

variable "copy_tags_to_snapshot" {
  description = "Copy tags to snapshots"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Security & Encryption
# -----------------------------------------------------------------------------

variable "storage_encrypted" {
  description = "Enable storage encryption"
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ID for encryption (uses AWS managed key if not provided)"
  type        = string
  default     = null
}

variable "deletion_protection" {
  description = "Enable deletion protection (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Monitoring
# -----------------------------------------------------------------------------

variable "performance_insights_enabled" {
  description = "Enable Performance Insights (overrides tier default)"
  type        = bool
  default     = null
}

variable "performance_insights_retention_period" {
  description = "Performance Insights retention in days (7, 31, 62, 93, 124, 155, 186, 217, 248, 279, 310, 341, 372, 403, 434, 465, 496, 527, 558, 589, 620, 651, 682, 713, 731)"
  type        = number
  default     = null
}

variable "performance_insights_kms_key_id" {
  description = "KMS key ID for Performance Insights"
  type        = string
  default     = null
}

variable "enabled_cloudwatch_logs_exports" {
  description = "List of log types to export to CloudWatch"
  type        = list(string)
  default     = null
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds (0, 1, 5, 10, 15, 30, 60)"
  type        = number
  default     = 0

  validation {
    condition     = contains([0, 1, 5, 10, 15, 30, 60], var.monitoring_interval)
    error_message = "monitoring_interval must be one of: 0, 1, 5, 10, 15, 30, 60"
  }
}

# -----------------------------------------------------------------------------
# Parameters
# -----------------------------------------------------------------------------

variable "cluster_parameters" {
  description = "List of cluster parameter overrides"
  type = list(object({
    name         = string
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = []
}

variable "instance_parameters" {
  description = "List of instance parameter overrides"
  type = list(object({
    name         = string
    value        = string
    apply_method = optional(string, "immediate")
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
