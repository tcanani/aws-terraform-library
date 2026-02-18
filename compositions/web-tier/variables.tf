# =============================================================================
# Web Tier Composition - Variables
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

variable "public_subnet_ids" {
  description = "Public subnet IDs for ALB"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for EC2 instances"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group ID for ALB"
  type        = string
}

variable "app_security_group_id" {
  description = "Security group ID for application instances"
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
# Compute Mode
# -----------------------------------------------------------------------------

variable "use_asg" {
  description = "Use Auto Scaling Group (true) or standalone EC2 (false). If null, resolved by tier (basic=false, others=true)"
  type        = bool
  default     = null
}

variable "ec2_subnet_id" {
  description = "Subnet ID for standalone EC2 (defaults to first public subnet). Only used when use_asg=false"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# ALB Configuration
# -----------------------------------------------------------------------------

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
  default     = null
}

variable "enable_deletion_protection" {
  description = "Enable ALB deletion protection"
  type        = bool
  default     = null
}

variable "idle_timeout" {
  description = "ALB idle timeout in seconds"
  type        = number
  default     = 60
}

variable "access_logs_bucket" {
  description = "S3 bucket for ALB access logs"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Target Group Configuration
# -----------------------------------------------------------------------------

variable "health_check_path" {
  description = "Health check path"
  type        = string
  default     = "/health"
}

variable "health_check_matcher" {
  description = "Health check response codes"
  type        = string
  default     = "200"
}

variable "target_port" {
  description = "Target port for application"
  type        = number
  default     = 80
}

variable "target_protocol" {
  description = "Target protocol (HTTP or HTTPS)"
  type        = string
  default     = "HTTP"
}

variable "deregistration_delay" {
  description = "Deregistration delay in seconds"
  type        = number
  default     = 30
}

variable "stickiness_enabled" {
  description = "Enable session stickiness"
  type        = bool
  default     = false
}

variable "stickiness_duration" {
  description = "Stickiness duration in seconds"
  type        = number
  default     = 86400
}

# -----------------------------------------------------------------------------
# EC2/ASG Configuration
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

variable "root_volume_size" {
  description = "Root volume size in GB"
  type        = number
  default     = 30
}

variable "enable_spot_instances" {
  description = "Enable spot instances in ASG"
  type        = bool
  default     = false
}

variable "spot_instance_types" {
  description = "Additional instance types for spot"
  type        = list(string)
  default     = []
}

variable "on_demand_percentage" {
  description = "Percentage of on-demand instances"
  type        = number
  default     = 100
}

variable "iam_instance_profile" {
  description = "IAM instance profile name"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Scaling Configuration
# -----------------------------------------------------------------------------

variable "enable_cpu_scaling" {
  description = "Enable CPU-based auto scaling"
  type        = bool
  default     = true
}

variable "cpu_target_value" {
  description = "Target CPU utilization for scaling"
  type        = number
  default     = 70
}

variable "scale_in_cooldown" {
  description = "Scale in cooldown in seconds"
  type        = number
  default     = 300
}

variable "scale_out_cooldown" {
  description = "Scale out cooldown in seconds"
  type        = number
  default     = 60
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
