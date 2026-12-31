mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      id     = "us-east-1"
      name   = "us-east-1"
      region = "us-east-1"
    }
  }
}

variables {
  name        = "app"
  environment = "dev"
}

run "works_without_a_database" {
  command = plan

  assert {
    condition     = aws_cloudwatch_dashboard.this.dashboard_name == "app-dev"
    error_message = "The dashboard must not depend on having a database."
  }
}
