# =============================================================================
# NLB Example
# =============================================================================
# Demonstrates a Network Load Balancer with TCP and TLS listeners.
# Creates an NLB with two target groups: one for TCP traffic on port 80
# and one for TLS-terminated traffic on port 443.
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

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "subnet_ids" {
  description = "Public subnet IDs for the NLB"
  type        = list(string)
}

variable "certificate_arn" {
  description = "ACM certificate ARN for TLS listener"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# NLB Module
# -----------------------------------------------------------------------------

module "nlb" {
  source  = "app.terraform.io/canani/module-nlb/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  # Internet-facing NLB
  internal = false

  # Target groups
  target_groups = {
    tcp = {
      port        = 80
      protocol    = "TCP"
      target_type = "ip"
      health_check = {
        protocol            = "TCP"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        interval            = 30
      }
    }
    tls = {
      port        = 443
      protocol    = "TCP"
      target_type = "ip"
      health_check = {
        protocol            = "TCP"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        interval            = 30
      }
    }
  }

  # Listeners
  listeners = concat(
    [
      {
        port             = 80
        protocol         = "TCP"
        target_group_key = "tcp"
      }
    ],
    var.certificate_arn != null ? [
      {
        port             = 443
        protocol         = "TLS"
        target_group_key = "tls"
        certificate_arn  = var.certificate_arn
        ssl_policy       = "ELBSecurityPolicy-TLS13-1-2-2021-06"
      }
    ] : []
  )

  tags = {
    Example = "nlb"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "nlb_id" {
  description = "NLB ID"
  value       = module.nlb.id
}

output "nlb_arn" {
  description = "NLB ARN"
  value       = module.nlb.arn
}

output "nlb_dns_name" {
  description = "NLB DNS name"
  value       = module.nlb.dns_name
}

output "nlb_zone_id" {
  description = "NLB Route53 zone ID"
  value       = module.nlb.zone_id
}

output "target_group_arns" {
  description = "Target group ARNs"
  value       = module.nlb.target_group_arns
}

output "listener_arns" {
  description = "Listener ARNs"
  value       = module.nlb.listener_arns
}

output "nlb_config" {
  description = "Resolved NLB configuration"
  value       = module.nlb.config
}
