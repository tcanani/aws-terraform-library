# =============================================================================
# Observability Stack Example
# =============================================================================
# Demonstrates CloudWatch Logs, Alarms, and Dashboard modules together.
# Creates log groups for application and ALB logs, alarms for key
# infrastructure metrics, and a unified dashboard for monitoring.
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
  default     = "example"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}

variable "tier" {
  description = "Infrastructure tier"
  type        = string
  default     = "standard"
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix for CloudWatch metrics"
  type        = string
  default     = "app/my-alb/1234567890"
}

variable "target_group_arn_suffix" {
  description = "Target group ARN suffix for CloudWatch metrics"
  type        = string
  default     = "targetgroup/my-tg/1234567890"
}

variable "autoscaling_group_name" {
  description = "Auto Scaling group name for CloudWatch alarms"
  type        = string
  default     = "my-asg"
}

variable "db_cluster_identifier" {
  description = "RDS cluster identifier for CloudWatch alarms"
  type        = string
  default     = "my-db-cluster"
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications (optional)"
  type        = string
  default     = ""
}

# -----------------------------------------------------------------------------
# CloudWatch Log Groups
# -----------------------------------------------------------------------------

module "logs" {
  source  = "app.terraform.io/canani/module-cloudwatch-logs/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  log_groups = {
    application = {
      name_suffix = "app"
    }
    alb = {
      name_suffix = "alb"
    }
    ecs = {
      name_suffix = "ecs"
    }
  }

  # Optional: set retention for all groups
  # retention_in_days = 30

  # Optional: encrypt with KMS
  # kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/..."

  # Optional: metric filters
  metric_filters = {
    error_count = {
      log_group_key    = "application"
      pattern          = "ERROR"
      metric_namespace = "${var.name}/Application"
      metric_name      = "ErrorCount"
    }
  }

  tags = {
    Example = "observability-stack"
  }
}

# -----------------------------------------------------------------------------
# CloudWatch Alarms
# -----------------------------------------------------------------------------

module "alarms" {
  source  = "app.terraform.io/canani/module-cloudwatch-alarms/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # Notification targets
  alarm_actions = var.sns_topic_arn != "" ? [var.sns_topic_arn] : []
  ok_actions    = var.sns_topic_arn != "" ? [var.sns_topic_arn] : []

  # ALB alarms
  alb_alarms = {
    main = {
      alb_arn_suffix                 = var.alb_arn_suffix
      target_group_arn_suffix        = var.target_group_arn_suffix
      target_5xx_threshold           = 10
      target_response_time_threshold = 2.0
      unhealthy_host_threshold       = 1
    }
  }

  # EC2/ASG alarms
  ec2_alarms = {
    main = {
      autoscaling_group_name = var.autoscaling_group_name
      cpu_high_threshold     = 80
      cpu_low_threshold      = 20
    }
  }

  # RDS alarms
  rds_alarms = {
    main = {
      db_cluster_identifier     = var.db_cluster_identifier
      cpu_high_threshold        = 80
      freeable_memory_threshold = 256000000 # ~256MB
      connections_threshold     = 100
    }
  }

  tags = {
    Example = "observability-stack"
  }
}

# -----------------------------------------------------------------------------
# CloudWatch Dashboard
# -----------------------------------------------------------------------------

module "dashboard" {
  source  = "app.terraform.io/canani/module-cloudwatch-dashboard/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  alb_config = {
    enabled                 = true
    alb_arn_suffix          = var.alb_arn_suffix
    target_group_arn_suffix = var.target_group_arn_suffix
  }

  ec2_config = {
    enabled                = true
    autoscaling_group_name = var.autoscaling_group_name
  }

  rds_config = {
    enabled               = true
    db_cluster_identifier = var.db_cluster_identifier
  }

  tags = {
    Example = "observability-stack"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "log_group_names" {
  description = "CloudWatch Log Group names"
  value       = module.logs.log_group_names
}

output "log_group_arns" {
  description = "CloudWatch Log Group ARNs"
  value       = module.logs.log_group_arns
}

output "alarm_arns" {
  description = "All CloudWatch alarm ARNs"
  value       = module.alarms.all_alarm_arns
}

output "alb_alarm_arns" {
  description = "ALB-specific alarm ARNs"
  value       = module.alarms.alb_alarm_arns
}

output "dashboard_name" {
  description = "CloudWatch Dashboard name"
  value       = module.dashboard.name
}

output "dashboard_url" {
  description = "CloudWatch Dashboard URL"
  value       = module.dashboard.url
}
