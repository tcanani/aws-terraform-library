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

  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:us-east-1:123456789012:log-group:mock"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }
}

variables {
  name        = "app"
  environment = "dev"
}

run "enterprise_records_s3_and_lambda_data_events" {
  command = apply

  variables {
    tier = "enterprise"
  }

  assert {
    condition = toset(flatten([
      for s in aws_cloudtrail.this.event_selector : [for d in s.data_resource : d.type]
    ])) == toset(["AWS::S3::Object", "AWS::Lambda::Function"])
    error_message = "Both S3 and Lambda data events must be recorded."
  }
}

run "bucket_accepts_only_this_trail" {
  command = apply

  assert {
    condition = alltrue([
      for s in jsondecode(aws_s3_bucket_policy.cloudtrail[0].policy).Statement :
      s.Condition.StringEquals["aws:SourceArn"] == "arn:aws:cloudtrail:us-east-1:123456789012:trail/app-dev-trail" if s.Effect == "Allow"
    ])
    error_message = "Trails of other accounts must not write to the bucket."
  }
}
