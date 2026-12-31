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

  mock_resource "aws_iam_instance_profile" {
    defaults = {
      arn = "arn:aws:iam::123456789012:instance-profile/mock"
    }
  }

  mock_resource "aws_launch_template" {
    defaults = {
      id             = "lt-0123456789abcdef0"
      latest_version = 7
    }
  }
}

variables {
  name               = "app"
  environment        = "dev"
  vpc_id             = "vpc-a"
  subnet_ids         = ["subnet-a"]
  security_group_ids = ["sg-a"]
  ami_id             = "ami-0123456789abcdef0"
  instance_types     = ["t3.small"]
}

run "template_changes_reach_the_group" {
  command = apply

  assert {
    condition     = aws_autoscaling_group.this.launch_template[0].version == "7"
    error_message = "With $Latest, Terraform sees no change and the instances are never replaced."
  }
}
