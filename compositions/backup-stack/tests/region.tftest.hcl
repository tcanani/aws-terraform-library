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

run "copy_needs_a_destination" {
  command = plan

  variables {
    enable_cross_region = true
  }

  expect_failures = [var.destination_region]
}

run "copy_goes_to_the_given_region" {
  command = plan

  variables {
    enable_cross_region = true
    destination_region  = "us-west-2"
  }

  assert {
    condition     = length(module.cross_region) == 1
    error_message = "The copy must be planned without the same-region warning."
  }
}
