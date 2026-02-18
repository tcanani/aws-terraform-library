# =============================================================================
# Target Group Module - Variables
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
  description = "VPC ID where target group will be created"
  type        = string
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
# Target Group Configuration
# -----------------------------------------------------------------------------

variable "port" {
  description = "Port on which targets receive traffic"
  type        = number
  default     = 80
}

variable "protocol" {
  description = "Protocol for routing traffic: HTTP or HTTPS"
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["HTTP", "HTTPS"], var.protocol)
    error_message = "protocol must be HTTP or HTTPS"
  }
}

variable "target_type" {
  description = "Type of target: instance, ip, lambda, or alb"
  type        = string
  default     = "instance"

  validation {
    condition     = contains(["instance", "ip", "lambda", "alb"], var.target_type)
    error_message = "target_type must be one of: instance, ip, lambda, alb"
  }
}

variable "protocol_version" {
  description = "Protocol version: HTTP1, HTTP2, or GRPC"
  type        = string
  default     = "HTTP1"

  validation {
    condition     = contains(["HTTP1", "HTTP2", "GRPC"], var.protocol_version)
    error_message = "protocol_version must be one of: HTTP1, HTTP2, GRPC"
  }
}

# -----------------------------------------------------------------------------
# Health Check Configuration
# -----------------------------------------------------------------------------

variable "health_check_enabled" {
  description = "Enable health checks"
  type        = bool
  default     = true
}

variable "health_check_path" {
  description = "Health check path"
  type        = string
  default     = "/health"
}

variable "health_check_port" {
  description = "Health check port (traffic-port uses target port)"
  type        = string
  default     = "traffic-port"
}

variable "health_check_protocol" {
  description = "Health check protocol"
  type        = string
  default     = null
}

variable "health_check_interval" {
  description = "Health check interval in seconds (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.health_check_interval == null || (var.health_check_interval >= 5 && var.health_check_interval <= 300)
    error_message = "health_check_interval must be between 5 and 300 seconds"
  }
}

variable "health_check_timeout" {
  description = "Health check timeout in seconds"
  type        = number
  default     = null

  validation {
    condition     = var.health_check_timeout == null || (var.health_check_timeout >= 2 && var.health_check_timeout <= 120)
    error_message = "health_check_timeout must be between 2 and 120 seconds"
  }
}

variable "healthy_threshold" {
  description = "Number of consecutive successful health checks"
  type        = number
  default     = null

  validation {
    condition     = var.healthy_threshold == null || (var.healthy_threshold >= 2 && var.healthy_threshold <= 10)
    error_message = "healthy_threshold must be between 2 and 10"
  }
}

variable "unhealthy_threshold" {
  description = "Number of consecutive failed health checks"
  type        = number
  default     = null

  validation {
    condition     = var.unhealthy_threshold == null || (var.unhealthy_threshold >= 2 && var.unhealthy_threshold <= 10)
    error_message = "unhealthy_threshold must be between 2 and 10"
  }
}

variable "health_check_matcher" {
  description = "HTTP codes to use when checking for a successful response"
  type        = string
  default     = "200-299"
}

# -----------------------------------------------------------------------------
# Deregistration & Slow Start
# -----------------------------------------------------------------------------

variable "deregistration_delay" {
  description = "Deregistration delay in seconds (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.deregistration_delay == null || (var.deregistration_delay >= 0 && var.deregistration_delay <= 3600)
    error_message = "deregistration_delay must be between 0 and 3600 seconds"
  }
}

variable "slow_start" {
  description = "Slow start duration in seconds (0 to disable)"
  type        = number
  default     = 0

  validation {
    condition     = var.slow_start >= 0 && var.slow_start <= 900
    error_message = "slow_start must be between 0 and 900 seconds"
  }
}

# -----------------------------------------------------------------------------
# Stickiness
# -----------------------------------------------------------------------------

variable "stickiness_enabled" {
  description = "Enable sticky sessions"
  type        = bool
  default     = false
}

variable "stickiness_type" {
  description = "Stickiness type: lb_cookie or app_cookie"
  type        = string
  default     = "lb_cookie"

  validation {
    condition     = contains(["lb_cookie", "app_cookie"], var.stickiness_type)
    error_message = "stickiness_type must be lb_cookie or app_cookie"
  }
}

variable "stickiness_duration" {
  description = "Stickiness duration in seconds"
  type        = number
  default     = 86400

  validation {
    condition     = var.stickiness_duration >= 1 && var.stickiness_duration <= 604800
    error_message = "stickiness_duration must be between 1 and 604800 seconds"
  }
}

variable "stickiness_cookie_name" {
  description = "Cookie name for app_cookie stickiness type"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Load Balancing Algorithm
# -----------------------------------------------------------------------------

variable "load_balancing_algorithm" {
  description = "Load balancing algorithm: round_robin or least_outstanding_requests"
  type        = string
  default     = "round_robin"

  validation {
    condition     = contains(["round_robin", "least_outstanding_requests"], var.load_balancing_algorithm)
    error_message = "load_balancing_algorithm must be round_robin or least_outstanding_requests"
  }
}

# -----------------------------------------------------------------------------
# Listener Attachment
# -----------------------------------------------------------------------------

variable "listener_arn" {
  description = "ALB listener ARN to attach this target group (optional)"
  type        = string
  default     = null
}

variable "listener_rule_priority" {
  description = "Priority for listener rule (1-50000)"
  type        = number
  default     = null
}

variable "listener_rule_conditions" {
  description = "Conditions for listener rule (path_pattern or host_header)"
  type = object({
    path_patterns = optional(list(string), [])
    host_headers  = optional(list(string), [])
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
