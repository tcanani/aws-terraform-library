# =============================================================================
# Transit Gateway Example
# =============================================================================
# Demonstrates a Transit Gateway connecting two VPCs (shared services and
# workload). Creates both VPCs using the VPC module, then connects them
# via Transit Gateway with automatic route table association.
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

# -----------------------------------------------------------------------------
# Shared Services VPC
# -----------------------------------------------------------------------------

module "vpc_shared" {
  source  = "app.terraform.io/canani/module-vpc/aws"
  version = "~> 1.0"

  name        = "${var.name}-shared"
  environment = var.environment
  tier        = var.tier

  cidr_block = "10.0.0.0/16"
  az_count   = 2

  tags = {
    Example = "transit-gateway"
    Role    = "shared-services"
  }
}

# -----------------------------------------------------------------------------
# Workload VPC
# -----------------------------------------------------------------------------

module "vpc_workload" {
  source  = "app.terraform.io/canani/module-vpc/aws"
  version = "~> 1.0"

  name        = "${var.name}-workload"
  environment = var.environment
  tier        = var.tier

  cidr_block = "10.1.0.0/16"
  az_count   = 2

  tags = {
    Example = "transit-gateway"
    Role    = "workload"
  }
}

# -----------------------------------------------------------------------------
# Transit Gateway
# -----------------------------------------------------------------------------

module "transit_gateway" {
  source  = "app.terraform.io/canani/module-transit-gateway/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # TGW configuration
  amazon_side_asn                 = 64512
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"

  # Attach both VPCs
  vpc_attachments = {
    shared = {
      vpc_id     = module.vpc_shared.id
      subnet_ids = module.vpc_shared.private_subnet_ids
      tags = {
        Name = "${var.name}-shared-attachment"
      }
    }
    workload = {
      vpc_id     = module.vpc_workload.id
      subnet_ids = module.vpc_workload.private_subnet_ids
      tags = {
        Name = "${var.name}-workload-attachment"
      }
    }
  }

  # Optional: enable cross-account sharing
  # enable_ram_sharing = true
  # ram_principals     = ["123456789012"]

  tags = {
    Example = "transit-gateway"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "transit_gateway_id" {
  description = "Transit Gateway ID"
  value       = module.transit_gateway.id
}

output "transit_gateway_arn" {
  description = "Transit Gateway ARN"
  value       = module.transit_gateway.arn
}

output "vpc_attachment_ids" {
  description = "VPC attachment IDs"
  value       = module.transit_gateway.vpc_attachment_ids
}

output "shared_vpc_id" {
  description = "Shared services VPC ID"
  value       = module.vpc_shared.id
}

output "shared_vpc_cidr" {
  description = "Shared services VPC CIDR"
  value       = module.vpc_shared.cidr_block
}

output "workload_vpc_id" {
  description = "Workload VPC ID"
  value       = module.vpc_workload.id
}

output "workload_vpc_cidr" {
  description = "Workload VPC CIDR"
  value       = module.vpc_workload.cidr_block
}

output "transit_gateway_config" {
  description = "Resolved Transit Gateway configuration"
  value       = module.transit_gateway.config
}
