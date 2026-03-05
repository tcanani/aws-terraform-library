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

variable "force_destroy" {
  type    = bool
  default = true
}

module "s3_bucket" {
  source = "../../../modules/regional/storage/s3-bucket"

  name          = var.name
  environment   = var.environment
  tier          = var.tier
  force_destroy = var.force_destroy
}

output "id" {
  value = module.s3_bucket.id
}

output "arn" {
  value = module.s3_bucket.arn
}

output "name" {
  value = module.s3_bucket.name
}

output "bucket" {
  value = module.s3_bucket.bucket
}

output "bucket_domain_name" {
  value = module.s3_bucket.bucket_domain_name
}
