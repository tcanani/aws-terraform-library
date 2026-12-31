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
  name                  = "app"
  environment           = "dev"
  vpc_id                = "vpc-0123456789abcdef0"
  public_subnet_ids     = ["subnet-0a", "subnet-0b"]
  private_subnet_ids    = ["subnet-0a", "subnet-0b"]
  alb_security_group_id = "sg-0a"
  app_security_group_id = "sg-0b"
  use_asg               = true
  ami_id                = "ami-0123456789abcdef0"
}

run "spot_types_reach_the_group" {
  command = plan

  variables {
    enable_spot_instances = true
    spot_instance_types   = ["t3a.large"]
  }

  assert {
    condition     = contains(module.asg[0].config.instance_types, "t3a.large")
    error_message = "The extra instance types must reach the Auto Scaling group."
  }
}
