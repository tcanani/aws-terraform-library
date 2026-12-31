# =============================================================================
# Lambda@Edge Module - Variables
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
  description = "Preset tier (basic/starter/standard/enterprise) or null for custom"
  type        = string
  default     = null

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Function Configuration
# -----------------------------------------------------------------------------

variable "description" {
  description = "Description of the Lambda@Edge function"
  type        = string
  default     = null
}

variable "runtime" {
  description = "Lambda runtime (nodejs24.x, python3.13)"
  type        = string

  validation {
    condition     = can(regex("^(nodejs|python)", var.runtime))
    error_message = "Lambda@Edge supports Node.js and Python runtimes only"
  }
}

variable "handler" {
  description = "Function entrypoint (e.g., index.handler)"
  type        = string
}

variable "filename" {
  description = "Path to the function deployment package (local .zip file)"
  type        = string
  default     = null
}

variable "source_code_hash" {
  description = "Base64-encoded SHA-256 of the package, which triggers a new deploy when it changes. When null, it is calculated from filename"
  type        = string
  default     = null
}

variable "s3_bucket" {
  description = "S3 bucket containing the function deployment package"
  type        = string
  default     = null
}

variable "s3_key" {
  description = "S3 key of the function deployment package"
  type        = string
  default     = null
}

variable "s3_object_version" {
  description = "S3 object version of the function deployment package"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Event Type
# -----------------------------------------------------------------------------

variable "event_type" {
  description = "CloudFront event type: viewer-request, viewer-response, origin-request, origin-response"
  type        = string

  validation {
    condition     = contains(["viewer-request", "viewer-response", "origin-request", "origin-response"], var.event_type)
    error_message = "event_type must be one of: viewer-request, viewer-response, origin-request, origin-response"
  }
}

# -----------------------------------------------------------------------------
# Runtime Configuration
# -----------------------------------------------------------------------------

variable "memory_size" {
  description = "Amount of memory in MB (overrides tier default). Viewer events: max 128 MB, origin events: max 10240 MB"
  type        = number
  default     = null

  validation {
    condition     = var.memory_size == null || (var.memory_size >= 128 && var.memory_size <= 10240)
    error_message = "memory_size must be between 128 and 10240 MB"
  }
}

variable "timeout" {
  description = "Function timeout in seconds (overrides tier default). Viewer events: max 5s, origin events: max 30s"
  type        = number
  default     = null

  validation {
    condition     = var.timeout == null || (var.timeout >= 1 && var.timeout <= 30)
    error_message = "timeout must be between 1 and 30 seconds"
  }
}

# -----------------------------------------------------------------------------
# IAM Configuration
# -----------------------------------------------------------------------------

variable "execution_role_arn" {
  description = "ARN of an existing IAM execution role (creates one if null)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

variable "log_retention_days" {
  description = "CloudWatch log group retention in days"
  type        = number
  default     = null

  validation {
    condition     = var.log_retention_days == null || contains([0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.log_retention_days)
    error_message = "log_retention_days must be a valid CloudWatch log retention value"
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
