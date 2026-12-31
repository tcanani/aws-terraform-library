# =============================================================================
# CodeDeploy Module - Variables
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
  default     = null

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Application Configuration
# -----------------------------------------------------------------------------

variable "enabled" {
  description = "Enable CodeDeploy resources (overrides tier default)"
  type        = bool
  default     = null
}

variable "compute_platform" {
  description = "Compute platform (Server, Lambda, or ECS)"
  type        = string
  default     = "Server"

  validation {
    condition     = contains(["Server", "Lambda", "ECS"], var.compute_platform)
    error_message = "compute_platform must be one of: Server, Lambda, ECS"
  }
}

# -----------------------------------------------------------------------------
# Deployment Configuration
# -----------------------------------------------------------------------------

variable "deployment_type" {
  description = "Deployment type IN_PLACE or BLUE_GREEN (overrides tier default)"
  type        = string
  default     = null
}

variable "deployment_config_name" {
  description = "Deployment configuration name (defaults to the all-at-once configuration of the compute platform)"
  type        = string
  default     = null
}

variable "deployment_option" {
  description = "Deployment option WITH_TRAFFIC_CONTROL or WITHOUT_TRAFFIC_CONTROL (overrides tier default)"
  type        = string
  default     = null
}

variable "minimum_healthy_hosts_type" {
  description = "Minimum healthy hosts type HOST_COUNT or FLEET_PERCENT (overrides tier default)"
  type        = string
  default     = null
}

variable "minimum_healthy_hosts_value" {
  description = "Minimum healthy hosts value (overrides tier default)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Rollback Configuration
# -----------------------------------------------------------------------------

variable "auto_rollback" {
  description = "Enable automatic rollback on deployment failure (overrides tier default)"
  type        = bool
  default     = null
}

variable "auto_rollback_events" {
  description = "Events that trigger automatic rollback"
  type        = list(string)
  default     = ["DEPLOYMENT_FAILURE"]
}

# -----------------------------------------------------------------------------
# Target Configuration
# -----------------------------------------------------------------------------

variable "ec2_tag_filters" {
  description = "EC2 tag filters for deployment target"
  type = list(object({
    key   = string
    type  = string
    value = string
  }))
  default = []
}

variable "autoscaling_groups" {
  description = "Auto Scaling group names for deployment"
  type        = list(string)
  default     = []
}

variable "ecs_service" {
  description = "ECS service deployment target"
  type = object({
    cluster_name = string
    service_name = string
  })
  default = null
}

# -----------------------------------------------------------------------------
# Load Balancer Configuration
# -----------------------------------------------------------------------------

variable "target_group_name" {
  description = "ALB target group name for traffic routing"
  type        = string
  default     = null
}

variable "target_group_pair" {
  description = "Blue/green deployment target group pair configuration"
  type = object({
    prod_target_group = string
    test_target_group = string
    prod_listener_arn = string
    test_listener_arn = optional(string)
  })
  default = null
}

# -----------------------------------------------------------------------------
# Notifications & Alarms
# -----------------------------------------------------------------------------

variable "trigger_sns_topic_arn" {
  description = "SNS topic ARN for deployment notifications"
  type        = string
  default     = null
}

variable "alarm_configuration" {
  description = "CloudWatch alarm configuration for rollback"
  type = object({
    alarms  = list(string)
    enabled = bool
  })
  default = null
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
