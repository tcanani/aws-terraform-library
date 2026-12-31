# =============================================================================
# RDS Instance Module - Variables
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
  description = "List of subnet IDs for the DB subnet group"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of security group IDs for the RDS instance"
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
  description = "Database engine (e.g., postgres, mysql, mariadb)"
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "Database engine version. With only the major version, RDS picks the minor one"
  type        = string
  default     = "17"
}

# -----------------------------------------------------------------------------
# Instance Configuration
# -----------------------------------------------------------------------------

variable "instance_class" {
  description = "RDS instance class (overrides tier default)"
  type        = string
  default     = null
}

variable "allocated_storage" {
  description = "Allocated storage in GB (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.allocated_storage == null || var.allocated_storage >= 20
    error_message = "allocated_storage must be at least 20 GB, the minimum for gp2 and gp3"
  }
}

variable "max_allocated_storage" {
  description = "Maximum storage for autoscaling in GB (null disables autoscaling)"
  type        = number
  default     = null
}

variable "storage_type" {
  description = "Storage type: gp3, io1, io2 (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.storage_type == null || contains(["gp2", "gp3", "io1", "io2"], var.storage_type)
    error_message = "storage_type must be one of: gp2, gp3, io1, io2"
  }
}

variable "iops" {
  description = "Provisioned IOPS (for io1/io2 storage types, overrides tier default)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# High Availability
# -----------------------------------------------------------------------------

variable "multi_az" {
  description = "Enable Multi-AZ deployment (overrides tier default)"
  type        = bool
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
    condition     = var.backup_retention_period == null || (var.backup_retention_period >= 0 && var.backup_retention_period <= 35)
    error_message = "backup_retention_period must be between 0 and 35"
  }
}

variable "backup_window" {
  description = "Preferred backup window (e.g., 03:00-04:00)"
  type        = string
  default     = "03:00-04:00"
}

variable "maintenance_window" {
  description = "Preferred maintenance window (e.g., Mon:04:00-Mon:05:00)"
  type        = string
  default     = "Mon:04:00-Mon:05:00"
}

# -----------------------------------------------------------------------------
# Deletion Protection
# -----------------------------------------------------------------------------

variable "deletion_protection" {
  description = "Enable deletion protection (overrides tier default)"
  type        = bool
  default     = null
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot when destroying"
  type        = bool
  default     = false
}

variable "final_snapshot_identifier" {
  description = "Name of the final snapshot (auto-generated if not provided)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Database Configuration
# -----------------------------------------------------------------------------

variable "database_name" {
  description = "Name of the default database to create"
  type        = string
  default     = null
}

variable "master_username" {
  description = "Master username for the database"
  type        = string
  default     = "dbadmin"
}

variable "manage_master_user_password" {
  description = "Let RDS manage the master user password via Secrets Manager"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "storage_encrypted" {
  description = "Enable storage encryption"
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ARN for storage encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Network
# -----------------------------------------------------------------------------

variable "publicly_accessible" {
  description = "Whether the instance is publicly accessible"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Monitoring
# -----------------------------------------------------------------------------

variable "performance_insights_enabled" {
  description = "Enable Performance Insights (overrides tier default)"
  type        = bool
  default     = null
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds (0 to disable)"
  type        = number
  default     = 0

  validation {
    condition     = contains([0, 1, 5, 10, 15, 30, 60], var.monitoring_interval)
    error_message = "monitoring_interval must be one of: 0, 1, 5, 10, 15, 30, 60"
  }
}

variable "monitoring_role_arn" {
  description = "ARN of the IAM role for enhanced monitoring"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Parameter Group
# -----------------------------------------------------------------------------

variable "parameter_group_family" {
  description = "Parameter group family (e.g., postgres17). Creates parameter group if set."
  type        = string
  default     = null
}

variable "parameters" {
  description = "Map of DB parameter name to value"
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# Miscellaneous
# -----------------------------------------------------------------------------

variable "apply_immediately" {
  description = "Apply changes immediately instead of during maintenance window"
  type        = bool
  default     = false
}

variable "auto_minor_version_upgrade" {
  description = "Enable automatic minor version upgrades"
  type        = bool
  default     = true
}

variable "copy_tags_to_snapshot" {
  description = "Copy tags to snapshots"
  type        = bool
  default     = true
}

variable "ca_cert_identifier" {
  description = "CA certificate identifier for the DB instance"
  type        = string
  default     = null
}

variable "enabled_cloudwatch_logs_exports" {
  description = "List of log types to export to CloudWatch"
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
