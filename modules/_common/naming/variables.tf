variable "project_name" {
  description = "Name of the project (used in resource names)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "Project name must contain only lowercase letters, numbers, and hyphens"
  }
}

variable "environment" {
  description = "Environment name (dev/staging/production)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be one of: dev, staging, production"
  }
}

variable "s3_suffix" {
  description = "Suffix for S3 bucket names (must be globally unique)"
  type        = string
  default     = ""
}
