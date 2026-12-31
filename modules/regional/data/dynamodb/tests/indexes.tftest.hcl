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
  hash_key    = "pk"
  global_secondary_indexes = [
    { name = "by-status", hash_key = "status", range_key = "created_at", range_key_type = "N" },
    { name = "by-owner", hash_key = "owner", projection_type = "KEYS_ONLY" }
  ]
}

run "indexes_scale_with_the_table" {
  command = plan

  variables {
    tier = "standard"
  }

  assert {
    condition     = toset(keys(aws_appautoscaling_policy.index)) == toset(["by-status-read", "by-status-write", "by-owner-read", "by-owner-write"])
    error_message = "Each index must scale its reads and its writes."
  }

  assert {
    condition     = aws_appautoscaling_target.index["by-status-write"].resource_id == "table/app-dev/index/by-status" && aws_appautoscaling_target.index["by-status-write"].scalable_dimension == "dynamodb:index:WriteCapacityUnits"
    error_message = "The target must be the index, not the table."
  }

  assert {
    condition     = toset(aws_dynamodb_table.this.attribute[*].name) == toset(["pk"])
    error_message = "DynamoDB refuses a table that declares attributes only its global indexes use."
  }
}

run "on_demand_tables_do_not_set_capacity" {
  command = plan

  variables {
    tier = "starter"
  }

  assert {
    condition     = length(aws_appautoscaling_target.index) == 0 && length(aws_dynamodb_global_secondary_index.this["by-owner"].provisioned_throughput) == 0
    error_message = "On-demand indexes have no capacity to set or scale."
  }
}
