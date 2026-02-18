# =============================================================================
# CloudWatch Alarms Module - Variables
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
# SNS Topics
# -----------------------------------------------------------------------------

variable "alarm_actions" {
  description = "List of ARNs to notify when alarm triggers (e.g., SNS topics)"
  type        = list(string)
  default     = []
}

variable "ok_actions" {
  description = "List of ARNs to notify when alarm returns to OK state"
  type        = list(string)
  default     = []
}

variable "insufficient_data_actions" {
  description = "List of ARNs to notify when there's insufficient data"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# ALB Alarms
# -----------------------------------------------------------------------------

variable "alb_alarms" {
  description = "ALB alarms configuration"
  type = map(object({
    alb_arn_suffix          = string
    target_group_arn_suffix = optional(string)

    # Thresholds (null = disabled)
    target_5xx_threshold           = optional(number)
    target_response_time_threshold = optional(number)
    unhealthy_host_threshold       = optional(number)
    request_count_threshold        = optional(number)

    # Override actions
    alarm_actions = optional(list(string))
    ok_actions    = optional(list(string))
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# EC2/ASG Alarms
# -----------------------------------------------------------------------------

variable "ec2_alarms" {
  description = "EC2/ASG alarms configuration"
  type = map(object({
    autoscaling_group_name = string

    # Thresholds (null = disabled)
    cpu_high_threshold    = optional(number)
    cpu_low_threshold     = optional(number)
    memory_high_threshold = optional(number) # Requires CloudWatch agent
    disk_high_threshold   = optional(number) # Requires CloudWatch agent

    # Override actions
    alarm_actions = optional(list(string))
    ok_actions    = optional(list(string))
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# RDS Alarms
# -----------------------------------------------------------------------------

variable "rds_alarms" {
  description = "RDS alarms configuration"
  type = map(object({
    db_cluster_identifier  = optional(string)
    db_instance_identifier = optional(string)

    # Thresholds (null = disabled)
    cpu_high_threshold        = optional(number)
    freeable_memory_threshold = optional(number) # Bytes
    free_storage_threshold    = optional(number) # Bytes
    connections_threshold     = optional(number)
    replica_lag_threshold     = optional(number) # Seconds

    # Override actions
    alarm_actions = optional(list(string))
    ok_actions    = optional(list(string))
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# ElastiCache Alarms
# -----------------------------------------------------------------------------

variable "elasticache_alarms" {
  description = "ElastiCache alarms configuration"
  type = map(object({
    replication_group_id = string

    # Thresholds (null = disabled)
    cpu_high_threshold         = optional(number)
    memory_high_threshold      = optional(number) # Percentage
    curr_connections_threshold = optional(number)
    evictions_threshold        = optional(number)

    # Override actions
    alarm_actions = optional(list(string))
    ok_actions    = optional(list(string))
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Custom Alarms
# -----------------------------------------------------------------------------

variable "custom_alarms" {
  description = "Custom CloudWatch alarms"
  type = map(object({
    namespace           = string
    metric_name         = string
    dimensions          = optional(map(string), {})
    comparison_operator = string # GreaterThanThreshold, LessThanThreshold, etc.
    threshold           = number
    evaluation_periods  = optional(number, 2)
    period              = optional(number, 300)
    statistic           = optional(string, "Average")
    extended_statistic  = optional(string) # Use instead of statistic for percentiles
    treat_missing_data  = optional(string, "missing")
    description         = optional(string)

    # Override actions
    alarm_actions = optional(list(string))
    ok_actions    = optional(list(string))
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
