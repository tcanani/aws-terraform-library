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
}

run "enterprise_lifecycle_has_no_empty_tag_filter" {
  command = plan

  variables {
    tier = "enterprise"
  }

  assert {
    condition     = alltrue([for r in aws_s3_bucket_lifecycle_configuration.this[0].rule : length(r.filter[0].and) == 0])
    error_message = "The \"and\" filter needs at least one tag."
  }
}

run "tagged_rule_and_delete_marker_cleanup" {
  command = plan

  variables {
    lifecycle_rules = [
      {
        id              = "tagged"
        prefix          = "tmp/"
        tags            = { ttl = "short" }
        expiration_days = 7
      },
      {
        id                           = "markers"
        expired_object_delete_marker = true
      }
    ]
  }

  assert {
    condition     = aws_s3_bucket_lifecycle_configuration.this[0].rule[0].filter[0].and[0].tags["ttl"] == "short"
    error_message = "Tags must stay in the filter."
  }

  assert {
    condition     = aws_s3_bucket_lifecycle_configuration.this[0].rule[1].expiration[0].expired_object_delete_marker
    error_message = "Delete marker clean-up must work without expiration_days."
  }
}
