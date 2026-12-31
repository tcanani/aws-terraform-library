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
  destination_region = "us-west-2"
  name               = "app"
  environment        = "dev"
  tier               = "enterprise"
  source_vault_name  = "vault"
}

run "enterprise_copy_has_a_valid_lifecycle" {
  command = plan

  assert {
    condition     = var.destination_cold_storage_after_days == null && local.destination_cold_storage_after_days == null
    error_message = "90 days of retention leave no room for 90 days of cold storage."
  }
}
