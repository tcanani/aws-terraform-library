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
  name              = "app"
  environment       = "dev"
  container_uri     = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app:1"
  enable_jwt_auth   = true
  jwt_discovery_url = "https://idp.example.com/.well-known/openid-configuration"
}

run "scopes_reach_the_authorizer" {
  command = plan

  variables {
    jwt_allowed_scopes = ["agent/invoke"]
  }

  assert {
    condition     = contains(aws_bedrockagentcore_agent_runtime.this.authorizer_configuration[0].custom_jwt_authorizer[0].allowed_scopes, "agent/invoke")
    error_message = "A scope restriction must not be ignored."
  }
}
