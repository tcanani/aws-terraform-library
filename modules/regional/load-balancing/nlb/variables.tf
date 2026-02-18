# =============================================================================
# NLB Module - Variables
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
  description = "VPC ID where NLB target groups will be created"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for NLB (public subnets for internet-facing, private for internal)"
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
# NLB Configuration
# -----------------------------------------------------------------------------

variable "internal" {
  description = "Whether the NLB is internal (true) or internet-facing (false)"
  type        = bool
  default     = false
}

variable "enable_cross_zone_load_balancing" {
  description = "Enable cross-zone load balancing (overrides tier default)"
  type        = bool
  default     = null
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection (overrides tier default)"
  type        = bool
  default     = null
}

variable "ip_address_type" {
  description = "IP address type: ipv4 or dualstack"
  type        = string
  default     = "ipv4"

  validation {
    condition     = contains(["ipv4", "dualstack"], var.ip_address_type)
    error_message = "ip_address_type must be ipv4 or dualstack"
  }
}

# -----------------------------------------------------------------------------
# Access Logs
# -----------------------------------------------------------------------------

variable "enable_access_logs" {
  description = "Enable access logs (overrides tier default)"
  type        = bool
  default     = null
}

variable "access_logs_bucket" {
  description = "S3 bucket name for access logs (required if access logs enabled)"
  type        = string
  default     = null
}

variable "access_logs_prefix" {
  description = "S3 prefix for access logs"
  type        = string
  default     = ""
}

# -----------------------------------------------------------------------------
# Listeners
# -----------------------------------------------------------------------------

variable "listeners" {
  description = "List of listener configurations"
  type = list(object({
    port             = number
    protocol         = optional(string, "TCP")
    target_group_key = string
    ssl_policy       = optional(string, null)
    certificate_arn  = optional(string, null)
  }))
  default = []

  validation {
    condition     = alltrue([for l in var.listeners : contains(["TCP", "UDP", "TCP_UDP", "TLS"], l.protocol)])
    error_message = "Listener protocol must be one of: TCP, UDP, TCP_UDP, TLS"
  }
}

# -----------------------------------------------------------------------------
# Target Groups
# -----------------------------------------------------------------------------

variable "target_groups" {
  description = "Map of target group configurations"
  type = map(object({
    port        = number
    protocol    = optional(string, "TCP")
    target_type = optional(string, "ip")
    health_check = optional(object({
      enabled             = optional(bool, true)
      protocol            = optional(string, "TCP")
      port                = optional(string, "traffic-port")
      path                = optional(string, null)
      healthy_threshold   = optional(number, 3)
      unhealthy_threshold = optional(number, 3)
      interval            = optional(number, 30)
    }), {})
    deregistration_delay = optional(number, 300)
    stickiness = optional(object({
      enabled = optional(bool, true)
      type    = optional(string, "source_ip")
    }), null)
  }))
  default = {}

  validation {
    condition     = alltrue([for tg in var.target_groups : contains(["TCP", "UDP", "TCP_UDP", "TLS"], tg.protocol)])
    error_message = "Target group protocol must be one of: TCP, UDP, TCP_UDP, TLS"
  }

  validation {
    condition     = alltrue([for tg in var.target_groups : contains(["instance", "ip", "alb"], tg.target_type)])
    error_message = "Target group target_type must be one of: instance, ip, alb"
  }
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
