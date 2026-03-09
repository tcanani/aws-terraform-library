# =============================================================================
# WordPress HA Standard - Variables
# =============================================================================

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Project name prefix"
  type        = string
  default     = "wordpress"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"

  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be one of: dev, staging, production"
  }
}

# -----------------------------------------------------------------------------
# Compute
# -----------------------------------------------------------------------------

variable "instance_type" {
  description = "EC2 instance type for WordPress"
  type        = string
  default     = "t3.small"
}

# -----------------------------------------------------------------------------
# Database
# -----------------------------------------------------------------------------

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.small"
}

variable "database_name" {
  description = "Database name for WordPress"
  type        = string
  default     = "wordpress"
}

# -----------------------------------------------------------------------------
# SSL/TLS
# -----------------------------------------------------------------------------

variable "certificate_arn" {
  description = "ACM certificate ARN for ALB HTTPS listener"
  type        = string
}

variable "cloudfront_certificate_arn" {
  description = "ACM certificate ARN for CloudFront (must be in us-east-1). Required if using custom domain."
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Domain
# -----------------------------------------------------------------------------

variable "domain_aliases" {
  description = "Custom domain names for CloudFront"
  type        = list(string)
  default     = []
}

variable "domain_name" {
  description = "Primary domain name for WordPress (e.g., www.example.com). Uses CloudFront domain if null."
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Monitoring
# -----------------------------------------------------------------------------

variable "alarm_email" {
  description = "Email address for alarm notifications"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# WordPress
# -----------------------------------------------------------------------------

variable "site_title" {
  description = "WordPress site title"
  type        = string
  default     = "WordPress on AWS"
}

variable "wp_admin_user" {
  description = "WordPress admin username"
  type        = string
  default     = "admin"
}

variable "wp_admin_password" {
  description = "WordPress admin password"
  type        = string
  sensitive   = true
}

variable "wp_admin_email" {
  description = "WordPress admin email"
  type        = string
}
