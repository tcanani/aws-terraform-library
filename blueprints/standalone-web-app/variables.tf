# =============================================================================
# Standalone Web App Blueprint - Variables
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
  default     = "standard"

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Networking
# -----------------------------------------------------------------------------

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones (if null, uses tier default count)"
  type        = list(string)
  default     = null
}

variable "nat_strategy" {
  description = "NAT strategy override: none, single, ha, per_az"
  type        = string
  default     = null

  validation {
    condition     = var.nat_strategy == null || contains(["none", "single", "ha", "per_az"], var.nat_strategy)
    error_message = "NAT strategy must be none, single, ha, or per_az"
  }
}

variable "enable_flow_logs" {
  description = "Enable VPC flow logs"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Compute
# -----------------------------------------------------------------------------

variable "ami_id" {
  description = "AMI ID for EC2 instances (if null, uses latest Amazon Linux 2023)"
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type (overrides tier default)"
  type        = string
  default     = null
}

variable "key_name" {
  description = "EC2 key pair name"
  type        = string
  default     = null
}

variable "min_size" {
  description = "Minimum ASG size (overrides tier default)"
  type        = number
  default     = null
}

variable "max_size" {
  description = "Maximum ASG size (overrides tier default)"
  type        = number
  default     = null
}

variable "desired_capacity" {
  description = "Desired ASG capacity (overrides tier default)"
  type        = number
  default     = null
}

variable "user_data" {
  description = "User data script for EC2 instances"
  type        = string
  default     = null
}

variable "iam_instance_profile" {
  description = "IAM instance profile name"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Load Balancer
# -----------------------------------------------------------------------------

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
  default     = null
}

variable "health_check_path" {
  description = "Health check path"
  type        = string
  default     = "/health"
}

variable "target_port" {
  description = "Target port for application"
  type        = number
  default     = 80
}

# -----------------------------------------------------------------------------
# Database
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
  description = "Database master password. It is kept in the Terraform state. When null, RDS manages it in Secrets Manager"
  type        = string
  default     = null
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Cache
# -----------------------------------------------------------------------------

variable "create_cache" {
  description = "Create ElastiCache Redis"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Observability
# -----------------------------------------------------------------------------

variable "create_observability" {
  description = "Create CloudWatch logs, alarms, and dashboard"
  type        = bool
  default     = true
}

variable "alarm_sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "kms_key_arn" {
  description = "KMS key ARN for encrypting all resources (database, cache, secrets)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Backup
# -----------------------------------------------------------------------------

variable "enable_backup" {
  description = "Enable backup stack for database and other resources"
  type        = bool
  default     = false
}

variable "backup_schedule" {
  description = "Backup schedule in AWS cron or rate expression"
  type        = string
  default     = null
}

variable "backup_selections" {
  description = "List of backup selections defining which resources to back up"
  type = list(object({
    name      = string
    resources = optional(list(string), [])
    selection_tags = optional(list(object({
      type  = string
      key   = string
      value = string
    })), [])
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Alarm SNS Topic
# -----------------------------------------------------------------------------

variable "create_alarm_sns_topic" {
  description = "Create a dedicated SNS topic for alarm notifications"
  type        = bool
  default     = false
}

variable "alarm_email" {
  description = "Email address for alarm notifications (creates SNS email subscription)"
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
