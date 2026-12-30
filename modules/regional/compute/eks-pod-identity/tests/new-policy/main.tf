# Attaches a policy that does not exist yet when the plan runs.

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}

variable "name" { type = string }
variable "environment" { type = string }
variable "cluster_arn" { type = string }
variable "service_account_namespace" { type = string }
variable "service_account_name" { type = string }

resource "aws_iam_policy" "this" {
  name   = "example"
  policy = jsonencode({ Version = "2012-10-17", Statement = [] })
}

module "identity" {
  source = "../.."

  name                      = var.name
  environment               = var.environment
  cluster_arn               = var.cluster_arn
  service_account_namespace = var.service_account_namespace
  service_account_name      = var.service_account_name
  managed_policy_arns       = [aws_iam_policy.this.arn]
}
