mock_provider "aws" {
  mock_resource "aws_launch_template" {
    defaults = {
      id = "lt-0123456789abcdef0"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

variables {
  name         = "app"
  environment  = "dev"
  cluster_name = "app-dev-eks"
  subnet_ids   = ["subnet-a", "subnet-b"]
}

run "defaults_leave_instance_metadata_untouched" {
  command = apply

  assert {
    condition     = length(aws_launch_template.this.metadata_options) == 0
    error_message = "IMDSv2 must stay opt-in, because turning it on replaces running nodes."
  }
}

run "imdsv1_is_refused_when_enabled" {
  command = plan

  variables {
    require_imdsv2 = true
  }

  assert {
    condition     = aws_launch_template.this.metadata_options[0].http_tokens == "required"
    error_message = "IMDSv1 must be refused."
  }

  assert {
    condition     = aws_launch_template.this.metadata_options[0].http_put_response_hop_limit == 1
    error_message = "Pods must not reach the node credentials by default."
  }
}

run "hop_limit_out_of_range_is_rejected" {
  command = plan

  variables {
    require_imdsv2 = true
    imds_hop_limit = 0
  }

  expect_failures = [var.imds_hop_limit]
}

run "hop_limit_without_imdsv2_is_rejected" {
  command = plan

  variables {
    imds_hop_limit = 2
  }

  expect_failures = [var.imds_hop_limit]
}
