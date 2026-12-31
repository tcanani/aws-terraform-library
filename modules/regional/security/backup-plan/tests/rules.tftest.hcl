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
  vault_name  = "vault"
}

run "enterprise_splits_snapshots_and_point_in_time_recovery" {
  command = apply

  variables {
    tier = "enterprise"
  }

  assert {
    condition     = length(aws_backup_plan.this.rule) == 2
    error_message = "Retention above 35 days needs a separate rule for continuous backups."
  }

  assert {
    condition = alltrue([
      for r in aws_backup_plan.this.rule : r.lifecycle[0].delete_after <= 35 if r.enable_continuous_backup
    ])
    error_message = "Continuous backups are kept for at most 35 days."
  }

  assert {
    condition     = one([for r in aws_backup_plan.this.rule : r.lifecycle[0].delete_after if !r.enable_continuous_backup]) == 90
    error_message = "Snapshots must keep the 90 days of the enterprise tier."
  }

  assert {
    condition     = alltrue([for r in aws_backup_plan.this.rule : startswith(r.schedule, "cron(")])
    error_message = "AWS Backup schedules must be cron expressions."
  }
}

run "short_continuous_backup_stays_in_one_rule" {
  command = apply

  variables {
    enable_continuous_backup = true
    delete_after_days        = 14
  }

  assert {
    condition     = length(aws_backup_plan.this.rule) == 1 && one(aws_backup_plan.this.rule).enable_continuous_backup
    error_message = "Retention within 35 days needs a single rule."
  }
}

run "cold_storage_needs_90_more_days" {
  command = plan

  variables {
    delete_after_days       = 90
    cold_storage_after_days = 30
  }

  expect_failures = [aws_backup_plan.this]
}

run "rate_schedule_is_rejected" {
  command = plan

  variables {
    schedule = "rate(4 hours)"
  }

  expect_failures = [var.schedule]
}
