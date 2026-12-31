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

mock_provider "random" {}

run "works_as_a_root_module" {
  command = plan

  variables {
    generate_password = true
  }

  assert {
    condition     = output.config.password_generated
    error_message = "The configuration output must not be sensitive."
  }
}
