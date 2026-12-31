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
  name                    = "app"
  environment             = "dev"
  vpc_id                  = "vpc-0123456789abcdef0"
  public_subnet_ids       = ["subnet-a", "subnet-b"]
  private_route_table_ids = ["rtb-a", "rtb-b", "rtb-c"]
}

run "more_route_tables_than_subnets" {
  command = plan

  variables {
    tier = "enterprise"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 2 && length(aws_route.private_nat) == 3
    error_message = "Every private route table needs a route, even with fewer NAT gateways."
  }
}

run "no_public_subnets" {
  command = plan

  variables {
    tier              = "standard"
    public_subnet_ids = []
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "Without public subnets there is no NAT gateway."
  }
}
