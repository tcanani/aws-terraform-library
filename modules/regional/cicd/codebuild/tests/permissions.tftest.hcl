mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      region = "us-east-1"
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

run "builds_reach_only_the_given_buckets" {
  command = plan

  variables {
    bucket_arns = ["arn:aws:s3:::artifacts"]
  }

  assert {
    condition = [
      for s in jsondecode(aws_iam_role_policy.codebuild.policy).Statement : s.Resource if contains(s.Action, "s3:GetObject")
    ] == [["arn:aws:s3:::artifacts", "arn:aws:s3:::artifacts/*"]]
    error_message = "The builds must not reach every bucket of the account."
  }
}

run "pipeline_builds_without_a_bucket_raise_a_warning" {
  command = plan

  expect_failures = [check.pipeline_bucket_is_known]
}
