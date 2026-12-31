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
}

variables {
  name               = "app"
  environment        = "dev"
  tier               = "standard"
  elasticache_alarms = { cache = { replication_group_id = "app-redis" } }
}

run "redis_alarms_use_metrics_of_the_replication_group" {
  command = plan

  assert {
    condition     = aws_cloudwatch_metric_alarm.elasticache_cpu_high["cache"].metric_name == "EngineCPUUtilization"
    error_message = "CPUUtilization has no data with ReplicationGroupId as the only dimension."
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.elasticache_memory_high["cache"].metric_name == "DatabaseMemoryUsageCountedForEvictPercentage"
    error_message = "DatabaseMemoryUsagePercentage has no data with ReplicationGroupId as the only dimension."
  }
}
