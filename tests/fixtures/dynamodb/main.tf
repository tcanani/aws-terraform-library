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

variable "hash_key" {
  type = string
}

module "dynamodb" {
  source = "../../../modules/regional/data/dynamodb"

  name        = var.name
  environment = var.environment
  hash_key    = var.hash_key
}

output "arn" {
  value = module.dynamodb.arn
}

output "name" {
  value = module.dynamodb.name
}

output "id" {
  value = module.dynamodb.id
}

output "hash_key" {
  value = module.dynamodb.config.hash_key
}
