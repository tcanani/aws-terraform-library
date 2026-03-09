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

module "cloudwatch_logs" {
  source = "../../../modules/regional/observability/cloudwatch-logs"

  name        = var.name
  environment = var.environment
}

output "arn" {
  value = module.cloudwatch_logs.arn
}

output "name" {
  value = module.cloudwatch_logs.name
}

output "log_group_count" {
  value = module.cloudwatch_logs.config.log_group_count
}
