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

variable "assume_role_policy" {
  type = string
}

module "iam_role" {
  source = "../../../modules/global/iam/iam-role"

  name               = var.name
  environment        = var.environment
  assume_role_policy = var.assume_role_policy
}

output "arn" {
  value = module.iam_role.arn
}

output "name" {
  value = module.iam_role.name
}

output "unique_id" {
  value = module.iam_role.unique_id
}
