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
  name          = "app"
  environment   = "dev"
  container_uri = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app:1"
}

run "inference_profiles_are_allowed" {
  command = plan

  assert {
    condition     = strcontains(aws_iam_role_policy.this[0].policy, "arn:aws:bedrock:*:123456789012:inference-profile/*")
    error_message = "Recent models are only available through inference profiles."
  }
}

run "models_can_be_limited" {
  command = plan

  variables {
    model_arns = ["arn:aws:bedrock:us-east-1::foundation-model/amazon.nova-lite-v1:0"]
  }

  assert {
    condition     = !strcontains(aws_iam_role_policy.this[0].policy, "foundation-model/*")
    error_message = "The caller must be able to limit the models."
  }
}
