# =============================================================================
# ALB Module - Variables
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
  description = "VPC ID where ALB will be created"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for ALB (must be public subnets for internet-facing)"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of security group IDs for ALB"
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
# ALB Configuration
# -----------------------------------------------------------------------------

variable "internal" {
  description = "Whether the ALB is internal (true) or internet-facing (false)"
  type        = bool
  default     = false
}

variable "idle_timeout" {
  description = "Idle timeout in seconds (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.idle_timeout == null || (var.idle_timeout >= 1 && var.idle_timeout <= 4000)
    error_message = "idle_timeout must be between 1 and 4000 seconds"
  }
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection (overrides tier default)"
  type        = bool
  default     = null
}

variable "enable_http2" {
  description = "Enable HTTP/2"
  type        = bool
  default     = true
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

variable "drop_invalid_header_fields" {
  description = "Drop invalid header fields"
  type        = bool
  default     = true
}

variable "preserve_host_header" {
  description = "Preserve the Host header"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Listener Configuration
# -----------------------------------------------------------------------------

variable "enable_https" {
  description = "Enable HTTPS listener"
  type        = bool
  default     = true
}

variable "enable_http" {
  description = "Enable HTTP listener"
  type        = bool
  default     = true
}

variable "http_to_https_redirect" {
  description = "Redirect HTTP to HTTPS (requires both listeners enabled)"
  type        = bool
  default     = true
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS listener"
  type        = string
  default     = null
}

variable "ssl_policy" {
  description = "SSL policy for HTTPS listener (overrides tier default)"
  type        = string
  default     = null
}

variable "default_action_type" {
  description = "Default action type for listeners: fixed-response or forward"
  type        = string
  default     = "fixed-response"

  validation {
    condition     = contains(["fixed-response", "forward"], var.default_action_type)
    error_message = "default_action_type must be fixed-response or forward"
  }
}

variable "default_target_group_arn" {
  description = "Default target group ARN (required if default_action_type is forward)"
  type        = string
  default     = null
}

variable "fixed_response_content_type" {
  description = "Content type for fixed response"
  type        = string
  default     = "text/plain"
}

variable "fixed_response_message" {
  description = "Message body for fixed response"
  type        = string
  default     = "OK"
}

variable "fixed_response_status_code" {
  description = "Status code for fixed response"
  type        = string
  default     = "200"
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
