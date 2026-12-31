# =============================================================================
# Lambda Module - Variables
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
# Function Configuration
# -----------------------------------------------------------------------------

variable "description" {
  description = "Description of the Lambda function"
  type        = string
  default     = null
}

variable "runtime" {
  description = "Lambda runtime (e.g., python3.13, nodejs24.x, provided.al2023)"
  type        = string
  default     = null
}

variable "handler" {
  description = "Function entrypoint (e.g., index.handler)"
  type        = string
  default     = null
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

variable "image_uri" {
  description = "ECR image URI for container-based Lambda"
  type        = string
  default     = null
}

variable "package_type" {
  description = "Lambda deployment package type: Zip or Image"
  type        = string
  default     = "Zip"

  validation {
    condition     = contains(["Zip", "Image"], var.package_type)
    error_message = "package_type must be one of: Zip, Image"
  }
}

# -----------------------------------------------------------------------------
# Runtime Configuration
# -----------------------------------------------------------------------------

variable "memory_size" {
  description = "Amount of memory in MB (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.memory_size == null || (var.memory_size >= 128 && var.memory_size <= 10240)
    error_message = "memory_size must be between 128 and 10240 MB"
  }
}

variable "timeout" {
  description = "Function timeout in seconds (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.timeout == null || (var.timeout >= 1 && var.timeout <= 900)
    error_message = "timeout must be between 1 and 900 seconds"
  }
}

variable "tracing_mode" {
  description = "X-Ray tracing mode: PassThrough or Active (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.tracing_mode == null || contains(["PassThrough", "Active"], var.tracing_mode)
    error_message = "tracing_mode must be one of: PassThrough, Active"
  }
}

variable "reserved_concurrent_executions" {
  description = "Reserved concurrent executions (-1 for unreserved)"
  type        = number
  default     = -1
}

variable "environment_variables" {
  description = "Environment variables for the Lambda function"
  type        = map(string)
  default     = {}
}

variable "layers" {
  description = "List of Lambda layer ARNs to attach"
  type        = list(string)
  default     = []
}

variable "architectures" {
  description = "Instruction set architecture (x86_64 or arm64)"
  type        = list(string)
  default     = ["x86_64"]

  validation {
    condition     = length(var.architectures) == 1 && contains(["x86_64", "arm64"], var.architectures[0])
    error_message = "architectures must contain exactly one of: x86_64, arm64"
  }
}

variable "ephemeral_storage_size" {
  description = "Ephemeral storage (/tmp) size in MB (512-10240)"
  type        = number
  default     = 512

  validation {
    condition     = var.ephemeral_storage_size >= 512 && var.ephemeral_storage_size <= 10240
    error_message = "ephemeral_storage_size must be between 512 and 10240 MB"
  }
}

# -----------------------------------------------------------------------------
# IAM Configuration
# -----------------------------------------------------------------------------

variable "policy_statements" {
  description = "Permissions of the function, added to the role created by this module"
  type = list(object({
    actions   = list(string)
    resources = list(string)
  }))
  default = []

  validation {
    condition     = length(var.policy_statements) == 0 || var.execution_role_arn == null
    error_message = "policy_statements only applies to the role created by this module: with execution_role_arn, add the permissions to that role"
  }
}

variable "execution_role_arn" {
  description = "ARN of an existing IAM execution role (creates one if null)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# VPC Configuration
# -----------------------------------------------------------------------------

variable "vpc_subnet_ids" {
  description = "List of subnet IDs for VPC-attached Lambda"
  type        = list(string)
  default     = []
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs for VPC-attached Lambda"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Permissions
# -----------------------------------------------------------------------------

variable "permissions" {
  description = "List of Lambda permissions (resource-based policy statements)"
  type = list(object({
    statement_id   = string
    action         = optional(string, "lambda:InvokeFunction")
    principal      = string
    source_arn     = optional(string)
    source_account = optional(string)
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "kms_key_arn" {
  description = "KMS key ARN for environment variable encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

variable "log_retention_days" {
  description = "CloudWatch log group retention in days"
  type        = number
  default     = 14

  validation {
    condition     = contains([0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.log_retention_days)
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
