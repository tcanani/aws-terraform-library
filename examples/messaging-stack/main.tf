# =============================================================================
# Messaging Stack Composition
# =============================================================================
# Sets up SNS topic with SQS queue subscription and dead-letter queue.
# Ideal for decoupled microservice communication patterns.
# =============================================================================

terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# -----------------------------------------------------------------------------
# Variables
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Project name"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "production"
}

variable "tier" {
  description = "Infrastructure tier"
  type        = string
  default     = "standard"
}

variable "notification_email" {
  description = "Email address for SNS notifications"
  type        = string
  default     = "ops@example.com"
}

# -----------------------------------------------------------------------------
# Messaging Stack Composition
# -----------------------------------------------------------------------------

module "messaging" {
  source  = "app.terraform.io/canani/composition-messaging-stack/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # SNS topic with email subscription
  create_sns = true

  sns_subscriptions = [
    {
      protocol = "email"
      endpoint = var.notification_email
    },
    {
      protocol             = "sqs"
      endpoint             = "arn:aws:sqs:us-east-1:123456789012:external-queue"
      raw_message_delivery = true
    }
  ]

  # SQS queue auto-subscribed to SNS
  create_sqs           = true
  sqs_subscribe_to_sns = true

  # Optional: EventBridge for event-driven patterns
  # create_eventbridge = true
  # eventbridge_rules = {
  #   order_created = {
  #     description   = "Route order creation events"
  #     event_pattern = jsonencode({
  #       source      = ["myapp.orders"]
  #       detail-type = ["OrderCreated"]
  #     })
  #     targets = [
  #       {
  #         arn = "arn:aws:sqs:us-east-1:123456789012:order-processor"
  #       }
  #     ]
  #   }
  # }

  tags = {
    Example = "messaging-stack"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "sns_topic_arn" {
  description = "SNS topic ARN"
  value       = module.messaging.sns_topic_arn
}

output "sns_topic_name" {
  description = "SNS topic name"
  value       = module.messaging.sns_topic_name
}

output "sqs_queue_url" {
  description = "SQS queue URL"
  value       = module.messaging.sqs_queue_url
}

output "sqs_queue_arn" {
  description = "SQS queue ARN"
  value       = module.messaging.sqs_queue_arn
}

output "sqs_dlq_url" {
  description = "SQS dead-letter queue URL"
  value       = module.messaging.sqs_dlq_url
}

output "config" {
  description = "Resolved messaging stack configuration"
  value       = module.messaging.config
}
