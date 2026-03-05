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

variable "vpc_id" {
  type = string
}

variable "type" {
  type = string
}

variable "app_port" {
  type = number
}

module "security_group" {
  source = "../../../modules/regional/security/security-group"

  name        = var.name
  environment = var.environment
  vpc_id      = var.vpc_id
  type        = var.type
  app_port    = var.app_port
}

output "id" {
  value = module.security_group.id
}

output "arn" {
  value = module.security_group.arn
}

output "name" {
  value = module.security_group.name
}

output "vpc_id" {
  value = module.security_group.vpc_id
}

output "type" {
  value = module.security_group.type
}
