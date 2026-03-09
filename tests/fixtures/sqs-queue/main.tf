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

module "sqs_queue" {
  source = "../../../modules/regional/messaging/sqs-queue"

  name        = var.name
  environment = var.environment
}

output "arn" {
  value = module.sqs_queue.arn
}

output "name" {
  value = module.sqs_queue.name
}

output "url" {
  value = module.sqs_queue.url
}
