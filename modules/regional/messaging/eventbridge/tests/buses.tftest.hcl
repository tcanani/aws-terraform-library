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
  name        = "app"
  environment = "dev"
  tier        = "standard"
  rules       = {
    nightly = {
      schedule_expression = "cron(0 0 * * ? *)"
      targets             = [{ arn = "arn:aws:sqs:us-east-1:123456789012:jobs" }]
    }
    orders = {
      event_pattern = "{\"source\":[\"app.orders\"]}"
      targets       = [{ arn = "arn:aws:sqs:us-east-1:123456789012:orders" }]
    }
  }
}

run "scheduled_rules_stay_on_the_default_bus" {
  command = plan

  assert {
    condition     = aws_cloudwatch_event_rule.this["nightly"].event_bus_name == "default"
    error_message = "AWS only runs scheduled rules on the default bus."
  }

  assert {
    condition     = aws_cloudwatch_event_rule.this["orders"].event_bus_name == "app-dev"
    error_message = "Event patterns must listen on the custom bus."
  }

  assert {
    condition     = alltrue([for k, t in aws_cloudwatch_event_target.this : t.event_bus_name == aws_cloudwatch_event_rule.this[startswith(k, "nightly") ? "nightly" : "orders"].event_bus_name])
    error_message = "Targets must be on the bus of their rule."
  }
}
