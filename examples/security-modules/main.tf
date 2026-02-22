# =============================================================================
# Security Modules Example
# =============================================================================
# Demonstrates WAF, KMS, and ACM modules working together.
# KMS key encrypts resources, ACM provides TLS certificates,
# and WAF protects an ALB with managed rules and rate limiting.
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

variable "domain_name" {
  description = "Domain name for ACM certificate"
  type        = string
}

variable "zone_id" {
  description = "Route 53 hosted zone ID for DNS validation"
  type        = string
}

variable "alb_arn" {
  description = "ALB ARN to associate with WAF"
  type        = string
}

# -----------------------------------------------------------------------------
# KMS Key
# -----------------------------------------------------------------------------

module "kms" {
  source  = "app.terraform.io/canani/module-kms/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  description  = "Encryption key for ${var.name} resources"
  create_alias = true

  # Optional: customize rotation
  # enable_key_rotation     = true
  # rotation_period_in_days = 180

  tags = {
    Example = "security-modules"
  }
}

# -----------------------------------------------------------------------------
# ACM Certificate
# -----------------------------------------------------------------------------

module "acm" {
  source  = "app.terraform.io/canani/module-acm/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  domain_name = var.domain_name
  zone_id     = var.zone_id

  # Include wildcard subdomain
  wildcard = true

  # DNS validation with automatic Route 53 records
  validation_method         = "DNS"
  create_validation_records = true
  wait_for_validation       = true

  tags = {
    Example = "security-modules"
  }
}

# -----------------------------------------------------------------------------
# WAF Web ACL
# -----------------------------------------------------------------------------

module "waf" {
  source  = "app.terraform.io/canani/module-waf/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  scope          = "REGIONAL"
  default_action = "allow"
  description    = "WAF for ${var.name} ALB"

  # Associate with ALB
  resource_arns = [var.alb_arn]

  # Optional: override tier defaults
  # enable_common_rules     = true
  # enable_known_bad_inputs = true
  # enable_sql_injection    = true
  # enable_rate_limiting    = true
  # rate_limit              = 2000

  tags = {
    Example = "security-modules"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "kms_key_id" {
  description = "KMS key ID"
  value       = module.kms.id
}

output "kms_key_arn" {
  description = "KMS key ARN"
  value       = module.kms.arn
}

output "kms_alias_name" {
  description = "KMS key alias"
  value       = module.kms.name
}

output "acm_certificate_arn" {
  description = "ACM certificate ARN"
  value       = module.acm.arn
}

output "acm_validated_arn" {
  description = "Validated ACM certificate ARN"
  value       = module.acm.validated_arn
}

output "acm_domain_name" {
  description = "ACM certificate domain name"
  value       = module.acm.domain_name
}

output "waf_web_acl_id" {
  description = "WAF Web ACL ID"
  value       = module.waf.id
}

output "waf_web_acl_arn" {
  description = "WAF Web ACL ARN"
  value       = module.waf.arn
}

output "waf_config" {
  description = "Resolved WAF configuration"
  value       = module.waf.config
}
