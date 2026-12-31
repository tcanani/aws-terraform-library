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

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }

  mock_resource "aws_launch_template" {
    defaults = {
      id = "lt-0123456789abcdef0"
    }
  }

  mock_data "aws_eks_cluster" {
    defaults = {
      vpc_config = [{ cluster_security_group_id = "sg-cluster" }]
    }
  }
}

variables {
  name         = "app"
  environment  = "dev"
  cluster_name = "app-dev-eks"
  subnet_ids   = ["subnet-a", "subnet-b"]
}

run "ssh_uses_the_launch_template" {
  command = apply

  variables {
    ssh_key_name              = "ops"
    source_security_group_ids = ["sg-bastion"]
  }

  assert {
    condition     = aws_launch_template.this.key_name == "ops" && length(aws_eks_node_group.this.remote_access) == 0
    error_message = "EKS rejects remote_access together with a launch template."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.ssh[0].security_group_id == "sg-cluster" && aws_vpc_security_group_ingress_rule.ssh[0].referenced_security_group_id == "sg-bastion"
    error_message = "SSH must be opened only to the given security groups."
  }
}

run "no_ssh_by_default" {
  command = apply

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.ssh) == 0
    error_message = "SSH must stay closed by default."
  }
}
