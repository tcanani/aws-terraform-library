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
  name               = "app"
  environment        = "dev"
  vpc_id             = "vpc-0123456789abcdef0"
  subnet_ids         = ["subnet-a", "subnet-b"]
  security_group_ids = ["sg-0123456789abcdef0"]
}

run "enterprise_keeps_backups_for_the_rds_maximum" {
  command = plan

  variables {
    tier = "enterprise"
  }

  assert {
    condition     = aws_rds_cluster.this.backup_retention_period == 35
    error_message = "RDS keeps automated backups for at most 35 days."
  }
}
