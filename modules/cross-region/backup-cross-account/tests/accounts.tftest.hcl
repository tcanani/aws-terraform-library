mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111111111111"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::111111111111:role/mock"
    }
  }
}

mock_provider "aws" {
  alias = "destination"

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "222222222222"
    }
  }

  mock_resource "aws_backup_vault" {
    defaults = {
      arn = "arn:aws:backup:us-east-1:222222222222:backup-vault:copies"
    }
  }
}

variables {
  name              = "app"
  environment       = "production"
  tier              = "enterprise"
  source_vault_name = "source"
}

run "copies_go_to_the_other_account" {
  command = apply

  assert {
    condition     = one([for rule in aws_backup_plan.this.rule : one(rule.copy_action).destination_vault_arn]) == "arn:aws:backup:us-east-1:222222222222:backup-vault:copies"
    error_message = "The vault must be created by the provider of the destination account."
  }

  assert {
    condition     = jsondecode(aws_backup_vault_policy.this[0].policy).Statement[0].Principal.AWS == ["arn:aws:iam::111111111111:root"]
    error_message = "The vault must accept copies from the source account."
  }
}

run "same_account_is_reported" {
  command = plan

  providers = {
    aws             = aws
    aws.destination = aws
  }

  expect_failures = [check.destination_is_another_account]
}
