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
  subnet_ids         = ["subnet-a", "subnet-b"]
  security_group_ids = ["sg-0123456789abcdef0"]
}

run "rds_manages_the_password_by_default" {
  command = plan

  assert {
    condition     = aws_rds_cluster.this.manage_master_user_password && length(random_password.master) == 0 && nonsensitive(output.master_password == null)
    error_message = "By default no password may reach the state."
  }
}

run "a_given_password_wins" {
  command = plan

  variables {
    master_password = "not-a-real-password"
  }

  assert {
    condition     = nonsensitive(aws_rds_cluster.this.master_password == "not-a-real-password") && aws_rds_cluster.this.manage_master_user_password == null && output.master_user_secret_arn == null
    error_message = "RDS refuses a password together with manage_master_user_password."
  }
}

run "a_password_is_generated_when_rds_does_not_manage_it" {
  command = plan

  variables {
    manage_master_user_password = false
  }

  assert {
    condition     = length(random_password.master) == 1 && aws_rds_cluster.this.manage_master_user_password == null
    error_message = "Without RDS and without a given password, the module generates one."
  }
}
