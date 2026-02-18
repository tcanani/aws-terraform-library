# =============================================================================
# EC2 Instance Module - Variables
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

variable "subnet_id" {
  description = "Subnet ID for the instance"
  type        = string
}

variable "security_group_ids" {
  description = "List of security group IDs for the instance"
  type        = list(string)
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
# Instance Configuration
# -----------------------------------------------------------------------------

variable "ami_id" {
  description = "AMI ID (uses latest Amazon Linux 2023 if not specified)"
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type (overrides tier default)"
  type        = string
  default     = null
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
  default     = null
}

variable "user_data" {
  description = "User data script (base64 encoded automatically)"
  type        = string
  default     = null
}

variable "user_data_base64" {
  description = "User data script (already base64 encoded)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Root Volume
# -----------------------------------------------------------------------------

variable "root_volume_size" {
  description = "Root volume size in GB (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.root_volume_size == null || var.root_volume_size >= 8
    error_message = "root_volume_size must be at least 8 GB"
  }
}

variable "root_volume_type" {
  description = "Root volume type (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.root_volume_type == null || contains(["gp2", "gp3", "io1", "io2"], var.root_volume_type)
    error_message = "root_volume_type must be one of: gp2, gp3, io1, io2"
  }
}

variable "root_volume_encrypted" {
  description = "Encrypt root volume"
  type        = bool
  default     = true
}

variable "root_volume_kms_key_id" {
  description = "KMS key ID for root volume encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Elastic IP
# -----------------------------------------------------------------------------

variable "associate_eip" {
  description = "Associate an Elastic IP (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Monitoring
# -----------------------------------------------------------------------------

variable "enable_detailed_monitoring" {
  description = "Enable detailed monitoring (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# IAM
# -----------------------------------------------------------------------------

variable "iam_instance_profile_arn" {
  description = "IAM instance profile ARN (created automatically if not provided)"
  type        = string
  default     = null
}

variable "iam_role_policies" {
  description = "List of IAM policy ARNs to attach to the instance role"
  type        = list(string)
  default     = []
}

variable "create_iam_role" {
  description = "Create IAM role and instance profile"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
