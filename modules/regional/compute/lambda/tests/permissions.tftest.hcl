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

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }
}

variables {
  name        = "app"
  environment = "dev"
  filename    = "lambda.zip"
  runtime     = "nodejs22.x"
  handler     = "index.handler"
}

run "no_policy_by_default" {
  command = plan

  assert {
    condition     = length(aws_iam_role_policy.this) == 0
    error_message = "No extra permission unless it is requested."
  }
}

run "policy_statements_reach_the_role" {
  command = plan

  variables {
    policy_statements = [{
      actions   = ["dynamodb:GetItem"]
      resources = ["arn:aws:dynamodb:us-east-1:123456789012:table/app"]
    }]
  }

  assert {
    condition     = jsondecode(aws_iam_role_policy.this[0].policy).Statement[0].Action == ["dynamodb:GetItem"]
    error_message = "The function must receive the permissions it asked for."
  }
}

run "statements_with_an_external_role_are_rejected" {
  command = plan

  variables {
    execution_role_arn = "arn:aws:iam::123456789012:role/external"
    policy_statements  = [{ actions = ["s3:GetObject"], resources = ["*"] }]
  }

  expect_failures = [var.policy_statements]
}

run "new_code_triggers_a_deploy" {
  command = plan

  variables {
    filename = "versions.tf" # any existing file
  }

  assert {
    condition     = aws_lambda_function.this.source_code_hash == filebase64sha256("versions.tf")
    error_message = "Without the hash, new code under the same file name is never deployed."
  }
}
