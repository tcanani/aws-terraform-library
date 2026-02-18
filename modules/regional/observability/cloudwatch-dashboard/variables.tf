# =============================================================================
# CloudWatch Dashboard Module - Variables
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
# ALB Widgets
# -----------------------------------------------------------------------------

variable "alb_config" {
  description = "ALB dashboard configuration"
  type = object({
    enabled                 = optional(bool, false)
    alb_arn_suffix          = optional(string)
    target_group_arn_suffix = optional(string)
  })
  default = {
    enabled = false
  }
}

# -----------------------------------------------------------------------------
# EC2/ASG Widgets
# -----------------------------------------------------------------------------

variable "ec2_config" {
  description = "EC2/ASG dashboard configuration"
  type = object({
    enabled                = optional(bool, false)
    autoscaling_group_name = optional(string)
  })
  default = {
    enabled = false
  }
}

# -----------------------------------------------------------------------------
# RDS Widgets
# -----------------------------------------------------------------------------

variable "rds_config" {
  description = "RDS dashboard configuration"
  type = object({
    enabled                = optional(bool, false)
    db_cluster_identifier  = optional(string)
    db_instance_identifier = optional(string)
  })
  default = {
    enabled = false
  }
}

# -----------------------------------------------------------------------------
# ElastiCache Widgets
# -----------------------------------------------------------------------------

variable "elasticache_config" {
  description = "ElastiCache dashboard configuration"
  type = object({
    enabled              = optional(bool, false)
    replication_group_id = optional(string)
  })
  default = {
    enabled = false
  }
}

# -----------------------------------------------------------------------------
# Custom Widgets
# -----------------------------------------------------------------------------

variable "custom_widgets" {
  description = "Custom dashboard widgets"
  type = list(object({
    type       = string # metric, text, alarm, log
    x          = number
    y          = number
    width      = number
    height     = number
    properties = any
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Dashboard Settings
# -----------------------------------------------------------------------------

variable "period_override" {
  description = "Default period override for all widgets (auto, inherit, or seconds)"
  type        = string
  default     = "auto"
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
