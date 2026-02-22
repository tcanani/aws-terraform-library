# =============================================================================
# VPC Basic Example
# =============================================================================
# Demonstrates the VPC module with different tier configurations.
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
  default     = "starter"
}

# -----------------------------------------------------------------------------
# VPC Module
# -----------------------------------------------------------------------------

module "vpc" {
  source  = "app.terraform.io/canani/module-vpc/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # Optional: Override tier defaults
  # az_count = 3
  # enable_flow_logs = true
  # flow_logs_destination = "cloudwatch"

  tags = {
    Example = "vpc-basic"
  }
}

# -----------------------------------------------------------------------------
# NAT Gateway Module
# -----------------------------------------------------------------------------

module "nat" {
  source  = "app.terraform.io/canani/module-nat/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id                  = module.vpc.id
  public_subnet_ids       = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.private_route_table_ids

  # Optional: Enable NAT for data subnets
  # enable_data_subnet_nat = true
  # data_route_table_ids   = module.vpc.data_route_table_ids

  tags = {
    Example = "vpc-basic"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = module.vpc.cidr_block
}

output "azs" {
  description = "Availability zones"
  value       = module.vpc.azs
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "data_subnet_ids" {
  description = "Data subnet IDs"
  value       = module.vpc.data_subnet_ids
}

output "config" {
  description = "Resolved VPC configuration"
  value       = module.vpc.config
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"
  value       = module.nat.ids
}

output "nat_public_ips" {
  description = "NAT Gateway public IPs"
  value       = module.nat.public_ips
}

output "nat_config" {
  description = "Resolved NAT configuration"
  value       = module.nat.config
}
