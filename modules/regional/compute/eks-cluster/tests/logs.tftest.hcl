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

mock_provider "tls" {}

variables {
  public_access_cidrs       = ["198.51.100.0/24"]
  name                      = "app"
  environment               = "dev"
  subnet_ids                = ["subnet-a", "subnet-b"]
  enabled_cluster_log_types = ["audit"]
}

run "log_group_is_the_one_eks_writes_to" {
  command = plan

  assert {
    condition     = aws_cloudwatch_log_group.this[0].name == "/aws/eks/${aws_eks_cluster.this[0].name}/cluster"
    error_message = "With another name, EKS creates its own log group, without retention."
  }
}
