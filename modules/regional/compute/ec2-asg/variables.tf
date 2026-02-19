# =============================================================================
# EC2 ASG Module - Variables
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

variable "subnet_ids" {
  description = "List of subnet IDs for ASG (typically private subnets)"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of security group IDs for instances"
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
# Instance Configuration
# -----------------------------------------------------------------------------

variable "ami_id" {
  description = "AMI ID for instances (uses latest Amazon Linux 2023 if not specified)"
  type        = string
  default     = null
}

variable "instance_types" {
  description = "List of instance types (overrides tier default)"
  type        = list(string)
  default     = null
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
  default     = null
}

variable "user_data" {
  description = "User data script (base64 encoded automatically)"
  type        = string
  default     = null
}

variable "user_data_base64" {
  description = "User data script (already base64 encoded)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Root Volume
# -----------------------------------------------------------------------------

variable "root_volume_size" {
  description = "Root volume size in GB (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.root_volume_size == null || var.root_volume_size >= 8
    error_message = "root_volume_size must be at least 8 GB"
  }
}

variable "root_volume_type" {
  description = "Root volume type (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.root_volume_type == null || contains(["gp2", "gp3", "io1", "io2"], var.root_volume_type)
    error_message = "root_volume_type must be one of: gp2, gp3, io1, io2"
  }
}

variable "root_volume_encrypted" {
  description = "Encrypt root volume"
  type        = bool
  default     = true
}

variable "root_volume_kms_key_id" {
  description = "KMS key ID for root volume encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Auto Scaling Configuration
# -----------------------------------------------------------------------------

variable "min_size" {
  description = "Minimum number of instances (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.min_size == null || var.min_size >= 0
    error_message = "min_size must be >= 0"
  }
}

variable "max_size" {
  description = "Maximum number of instances (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.max_size == null || var.max_size >= 1
    error_message = "max_size must be >= 1"
  }
}

variable "desired_capacity" {
  description = "Desired number of instances (defaults to min_size)"
  type        = number
  default     = null
}

variable "health_check_type" {
  description = "Health check type: EC2 or ELB"
  type        = string
  default     = "ELB"

  validation {
    condition     = contains(["EC2", "ELB"], var.health_check_type)
    error_message = "health_check_type must be EC2 or ELB"
  }
}

variable "health_check_grace_period" {
  description = "Health check grace period in seconds"
  type        = number
  default     = 300
}

variable "default_cooldown" {
  description = "Default cooldown period in seconds"
  type        = number
  default     = 300
}

variable "wait_for_capacity_timeout" {
  description = "Timeout for waiting for capacity"
  type        = string
  default     = "10m"
}

# -----------------------------------------------------------------------------
# CPU Scaling Policy
# -----------------------------------------------------------------------------

variable "enable_cpu_scaling" {
  description = "Enable CPU-based target tracking scaling policy (overrides tier default)"
  type        = bool
  default     = null
}

variable "cpu_target_value" {
  description = "Target CPU utilization percentage for scaling"
  type        = number
  default     = null

  validation {
    condition     = var.cpu_target_value == null || (var.cpu_target_value > 0 && var.cpu_target_value <= 100)
    error_message = "cpu_target_value must be between 1 and 100"
  }
}

variable "scale_in_cooldown" {
  description = "Scale in cooldown in seconds"
  type        = number
  default     = null
}

variable "scale_out_cooldown" {
  description = "Scale out cooldown in seconds"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Update Strategy
# -----------------------------------------------------------------------------

variable "instance_refresh_enabled" {
  description = "Enable instance refresh for rolling updates"
  type        = bool
  default     = true
}

variable "instance_refresh_min_healthy" {
  description = "Minimum healthy percentage during instance refresh"
  type        = number
  default     = 50
}

variable "instance_refresh_warmup" {
  description = "Instance warmup time in seconds during refresh"
  type        = number
  default     = 300
}

# -----------------------------------------------------------------------------
# Spot Configuration (Enterprise)
# -----------------------------------------------------------------------------

variable "enable_spot" {
  description = "Enable spot instances (overrides tier default)"
  type        = bool
  default     = null
}

variable "spot_allocation_strategy" {
  description = "Spot allocation strategy"
  type        = string
  default     = "capacity-optimized"

  validation {
    condition     = contains(["capacity-optimized", "lowest-price", "price-capacity-optimized"], var.spot_allocation_strategy)
    error_message = "spot_allocation_strategy must be one of: capacity-optimized, lowest-price, price-capacity-optimized"
  }
}

variable "on_demand_base_capacity" {
  description = "Minimum on-demand instances (overrides tier default)"
  type        = number
  default     = null
}

variable "on_demand_percentage" {
  description = "Percentage of on-demand instances above base capacity"
  type        = number
  default     = 0

  validation {
    condition     = var.on_demand_percentage >= 0 && var.on_demand_percentage <= 100
    error_message = "on_demand_percentage must be between 0 and 100"
  }
}

# -----------------------------------------------------------------------------
# Monitoring
# -----------------------------------------------------------------------------

variable "enable_detailed_monitoring" {
  description = "Enable detailed monitoring (overrides tier default)"
  type        = bool
  default     = null
}

variable "enabled_metrics" {
  description = "List of ASG metrics to enable"
  type        = list(string)
  default = [
    "GroupMinSize",
    "GroupMaxSize",
    "GroupDesiredCapacity",
    "GroupInServiceInstances",
    "GroupPendingInstances",
    "GroupStandbyInstances",
    "GroupTerminatingInstances",
    "GroupTotalInstances"
  ]
}

# -----------------------------------------------------------------------------
# Target Group Attachment
# -----------------------------------------------------------------------------

variable "target_group_arns" {
  description = "List of target group ARNs to attach"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# IAM
# -----------------------------------------------------------------------------

variable "iam_instance_profile_arn" {
  description = "IAM instance profile ARN (created automatically if not provided)"
  type        = string
  default     = null
}

variable "iam_role_policies" {
  description = "List of IAM policy ARNs to attach to the instance role"
  type        = list(string)
  default     = []
}

variable "create_iam_role" {
  description = "Create IAM role and instance profile"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}

variable "instance_tags" {
  description = "Additional tags for instances (propagated by ASG)"
  type        = map(string)
  default     = {}
}
