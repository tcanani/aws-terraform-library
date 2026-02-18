# =============================================================================
# Route 53 Failover Module - Variables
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

variable "domain_name" {
  description = "Domain name for the hosted zone (e.g., example.com)"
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
# Hosted Zone
# -----------------------------------------------------------------------------

variable "create_hosted_zone" {
  description = "Create a new Route 53 hosted zone"
  type        = bool
  default     = true
}

variable "hosted_zone_id" {
  description = "Existing hosted zone ID (if create_hosted_zone is false)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Primary Region
# -----------------------------------------------------------------------------

variable "primary_record_name" {
  description = "DNS record name for the primary endpoint (e.g., app.example.com)"
  type        = string
}

variable "primary_alb_dns_name" {
  description = "Primary region ALB DNS name"
  type        = string
}

variable "primary_alb_zone_id" {
  description = "Primary region ALB hosted zone ID"
  type        = string
}

# -----------------------------------------------------------------------------
# Secondary Region
# -----------------------------------------------------------------------------

variable "secondary_alb_dns_name" {
  description = "Secondary region ALB DNS name"
  type        = string
}

variable "secondary_alb_zone_id" {
  description = "Secondary region ALB hosted zone ID"
  type        = string
}

# -----------------------------------------------------------------------------
# Health Check
# -----------------------------------------------------------------------------

variable "health_check_path" {
  description = "Health check path"
  type        = string
  default     = "/health"
}

variable "health_check_port" {
  description = "Health check port"
  type        = number
  default     = 443
}

variable "health_check_type" {
  description = "Health check type: HTTP, HTTPS, TCP"
  type        = string
  default     = "HTTPS"

  validation {
    condition     = contains(["HTTP", "HTTPS", "TCP"], var.health_check_type)
    error_message = "Must be HTTP, HTTPS, or TCP"
  }
}

variable "health_check_interval" {
  description = "Health check interval in seconds (10 or 30)"
  type        = number
  default     = null

  validation {
    condition     = var.health_check_interval == null || contains([10, 30], var.health_check_interval)
    error_message = "Must be 10 or 30"
  }
}

variable "health_check_failure_threshold" {
  description = "Number of consecutive failures before marking unhealthy"
  type        = number
  default     = null
}

variable "enable_health_check_notification" {
  description = "Enable SNS notification for health check status changes"
  type        = bool
  default     = true
}

variable "health_check_sns_topic_arn" {
  description = "SNS topic ARN for health check notifications"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Additional Records
# -----------------------------------------------------------------------------

variable "additional_failover_records" {
  description = "Additional DNS records with failover routing"
  type = map(object({
    record_name            = string
    primary_alb_dns_name   = string
    primary_alb_zone_id    = string
    secondary_alb_dns_name = string
    secondary_alb_zone_id  = string
    health_check_path      = optional(string, "/health")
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
