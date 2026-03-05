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

variable "parameter_name" {
  type = string
}

variable "value" {
  type = string
}

variable "type" {
  type = string
}

module "ssm_parameter" {
  source = "../../../modules/regional/security/ssm-parameter"

  name           = var.name
  environment    = var.environment
  parameter_name = var.parameter_name
  value          = var.value
  type           = var.type
}

output "arn" {
  value = module.ssm_parameter.arn
}

output "name" {
  value = module.ssm_parameter.name
}
