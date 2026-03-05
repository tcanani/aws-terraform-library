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
  region  = var.aws_region
  profile = var.aws_profile
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "aws_profile" {
  type    = string
  default = "BureauIT"
}

variable "name" {
  type = string
}

variable "environment" {
  type = string
}

variable "tier" {
  type = string
}

module "vpc" {
  source = "../../../modules/regional/networking/vpc"

  name        = var.name
  environment = var.environment
  tier        = var.tier
}

output "id" {
  value = module.vpc.id
}

output "arn" {
  value = module.vpc.arn
}

output "name" {
  value = module.vpc.name
}

output "cidr_block" {
  value = module.vpc.cidr_block
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}
