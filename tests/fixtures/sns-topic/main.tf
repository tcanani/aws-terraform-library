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

module "sns_topic" {
  source = "../../../modules/regional/messaging/sns-topic"

  name        = var.name
  environment = var.environment
}

output "arn" {
  value = module.sns_topic.arn
}

output "name" {
  value = module.sns_topic.name
}

output "id" {
  value = module.sns_topic.id
}
