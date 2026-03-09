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

variable "policy" {
  type = string
}

module "iam_policy" {
  source = "../../../modules/global/iam/iam-policy"

  name        = var.name
  environment = var.environment
  policy      = var.policy
}

output "arn" {
  value = module.iam_policy.arn
}

output "name" {
  value = module.iam_policy.name
}

output "policy_id" {
  value = module.iam_policy.policy_id
}
