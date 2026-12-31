mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      id     = "us-east-1"
      region = "us-east-1"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

variables {
  name        = "app"
  environment = "dev"
}

run "cis_uses_the_regional_standard_arn" {
  command = apply

  variables {
    tier = "standard"
  }

  assert {
    condition = contains(
      [for s in aws_securityhub_standards_subscription.this : s.standards_arn],
      "arn:aws:securityhub:us-east-1::standards/cis-aws-foundations-benchmark/v/5.0.0"
    )
    error_message = "Only CIS 1.2.0 uses the ruleset ARN. Later versions are regional standards."
  }
}
