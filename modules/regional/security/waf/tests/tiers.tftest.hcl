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

run "starter_blocks_something" {
  command = plan

  variables {
    tier = "starter"
  }

  assert {
    condition     = length(aws_wafv2_web_acl.this.rule) >= 3
    error_message = "A firewall without rules only gives a false sense of safety."
  }
}
