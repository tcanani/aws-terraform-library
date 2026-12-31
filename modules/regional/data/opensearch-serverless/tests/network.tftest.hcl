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

run "private_access_needs_an_endpoint" {
  command = plan

  variables {
    network_policy_type = "vpc"
  }

  expect_failures = [aws_opensearchserverless_security_policy.network]
}

run "public_policy_has_no_empty_endpoint_list" {
  command = plan

  variables {
    network_policy_type = "public"
  }

  assert {
    condition     = !strcontains(aws_opensearchserverless_security_policy.network.policy, "SourceVPCEndpoints")
    error_message = "A null endpoint list must not be sent."
  }
}
