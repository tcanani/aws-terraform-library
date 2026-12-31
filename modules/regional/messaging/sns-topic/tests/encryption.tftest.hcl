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

  mock_resource "aws_kms_key" {
    defaults = {
      arn = "arn:aws:kms:us-east-1:123456789012:key/mock"
    }
  }

  mock_resource "aws_sns_topic" {
    defaults = {
      arn = "arn:aws:sns:us-east-1:123456789012:app-dev"
    }
  }
}

variables {
  name        = "app"
  environment = "dev"
  tier        = "standard"
}

run "keeps_the_aws_managed_key_by_default" {
  command = plan

  assert {
    condition     = aws_sns_topic.this.kms_master_key_id == "alias/aws/sns" && length(aws_kms_key.this) == 0
    error_message = "The key must stay the same unless create_kms_key is set."
  }
}

run "own_key_allows_other_services" {
  command = apply

  variables {
    create_kms_key = true
  }

  assert {
    condition     = aws_sns_topic.this.kms_master_key_id == aws_kms_key.this[0].arn
    error_message = "The topic must use the key created here."
  }

  assert {
    condition = anytrue([
      for s in jsondecode(aws_kms_key.this[0].policy).Statement :
      contains(flatten([try(s.Principal.Service, [])]), "cloudwatch.amazonaws.com") && contains(s.Action, "kms:GenerateDataKey*")
    ])
    error_message = "cloudwatch.amazonaws.com must be able to use the key, or its messages never arrive."
  }
}

run "no_key_without_encryption" {
  command = plan

  variables {
    enable_encryption = false
    create_kms_key    = true
  }

  assert {
    condition     = length(aws_kms_key.this) == 0
    error_message = "A key is not needed when encryption is off."
  }
}
