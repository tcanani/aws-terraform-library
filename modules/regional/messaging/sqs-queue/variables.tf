# =============================================================================
# SQS Queue Module - Variables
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
# Queue Configuration
# -----------------------------------------------------------------------------

variable "fifo_queue" {
  description = "Enable FIFO queue (queue name will be suffixed with .fifo)"
  type        = bool
  default     = false
}

variable "content_based_deduplication" {
  description = "Enable content-based deduplication for FIFO queues"
  type        = bool
  default     = false
}

variable "delay_seconds" {
  description = "Time in seconds that the delivery of all messages in the queue will be delayed (0-900)"
  type        = number
  default     = 0
}

variable "max_message_size" {
  description = "Maximum message size in bytes (1024-262144)"
  type        = number
  default     = 262144
}

variable "receive_wait_time_seconds" {
  description = "Time for which a ReceiveMessage call will wait for a message to arrive (0-20, long polling)"
  type        = number
  default     = 0
}

variable "message_retention_seconds" {
  description = "Number of seconds to retain a message (60-1209600, overrides tier default)"
  type        = number
  default     = null
}

variable "visibility_timeout_seconds" {
  description = "Visibility timeout for the queue in seconds (0-43200, overrides tier default)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "enable_encryption" {
  description = "Enable server-side encryption (overrides tier default)"
  type        = bool
  default     = null
}

variable "kms_master_key_id" {
  description = "KMS key ID for encryption (defaults to alias/aws/sqs when encryption is enabled)"
  type        = string
  default     = null
}

variable "create_kms_key" {
  description = "Create a customer managed key for the queue instead of using kms_master_key_id. Needed when other AWS services send messages to an encrypted queue"
  type        = bool
  default     = false

  validation {
    condition     = !var.create_kms_key || var.kms_master_key_id == null
    error_message = "Use either create_kms_key or kms_master_key_id, not both"
  }
}

variable "kms_service_principals" {
  description = "AWS services allowed to use the key created by create_kms_key"
  type        = list(string)
  default     = ["sns.amazonaws.com", "events.amazonaws.com", "s3.amazonaws.com"]
}

# -----------------------------------------------------------------------------
# Dead Letter Queue
# -----------------------------------------------------------------------------

variable "create_dlq" {
  description = "Create a dead-letter queue (overrides tier default)"
  type        = bool
  default     = null
}

variable "max_receive_count" {
  description = "Number of times a message can be received before being sent to DLQ (overrides tier default)"
  type        = number
  default     = null
}

variable "dlq_message_retention_seconds" {
  description = "Number of seconds to retain messages in the DLQ"
  type        = number
  default     = 1209600
}

# -----------------------------------------------------------------------------
# Access Policy
# -----------------------------------------------------------------------------

variable "policy" {
  description = "SQS queue policy JSON document"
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
