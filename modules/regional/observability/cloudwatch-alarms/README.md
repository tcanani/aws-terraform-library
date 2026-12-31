# CloudWatch Alarms Module

Terraform module for creating Amazon CloudWatch Alarms with tier-based thresholds for ALB, EC2/ASG, RDS, and ElastiCache.

## Features

- **Tier-based Thresholds**: Preset thresholds for starter (lenient), standard (balanced), and enterprise (strict)
- **ALB Alarms**: 5xx errors, response time, unhealthy hosts
- **EC2/ASG Alarms**: CPU high/low
- **RDS Alarms**: CPU high, database connections
- **ElastiCache Alarms**: CPU high, memory usage
- **Custom Alarms**: Support for any CloudWatch metric

## Usage

### Basic with SNS

```hcl
module "alarms" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/observability/cloudwatch-alarms?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]

  alb_alarms = {
    main = {
      alb_arn_suffix         = module.alb.arn_suffix
      target_group_arn_suffix = module.target_group.arn_suffix
    }
  }

  ec2_alarms = {
    web = {
      autoscaling_group_name = module.asg.autoscaling_group_name
    }
  }

  rds_alarms = {
    main = {
      db_cluster_identifier = module.aurora.cluster_identifier
    }
  }

  elasticache_alarms = {
    cache = {
      replication_group_id = module.redis.replication_group_id
    }
  }
}
```

### Custom Thresholds

```hcl
module "alarms" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/observability/cloudwatch-alarms?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  alarm_actions = [aws_sns_topic.alerts.arn]

  alb_alarms = {
    main = {
      alb_arn_suffix            = module.alb.arn_suffix
      target_5xx_threshold      = 1    # Very strict
      target_response_time_threshold = 0.3  # 300ms
    }
  }

  rds_alarms = {
    main = {
      db_cluster_identifier = module.aurora.cluster_identifier
      cpu_high_threshold    = 60  # Stricter than tier default
      connections_threshold = 50
    }
  }
}
```

### Custom Alarms

```hcl
module "alarms" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/observability/cloudwatch-alarms?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  alarm_actions = [aws_sns_topic.alerts.arn]

  custom_alarms = {
    lambda_errors = {
      namespace           = "AWS/Lambda"
      metric_name         = "Errors"
      comparison_operator = "GreaterThanThreshold"
      threshold           = 0
      evaluation_periods  = 1
      period              = 60
      statistic           = "Sum"
      dimensions = {
        FunctionName = "my-function"
      }
      description = "Lambda function has errors"
    }

    api_latency_p99 = {
      namespace           = "AWS/ApiGateway"
      metric_name         = "Latency"
      comparison_operator = "GreaterThanThreshold"
      threshold           = 1000
      extended_statistic  = "p99"
      dimensions = {
        ApiName = "my-api"
      }
    }
  }
}
```

## Tier Default Thresholds

| Metric | Starter | Standard | Enterprise |
|--------|---------|----------|------------|
| ALB 5xx Errors | 50 | 20 | 5 |
| ALB Response Time | 2.0s | 1.0s | 0.5s |
| ALB Unhealthy Hosts | 1 | 1 | 1 |
| EC2 CPU High | 90% | 80% | 70% |
| EC2 CPU Low | 10% | 20% | 30% |
| RDS CPU High | 90% | 80% | 70% |
| RDS Connections | 100 | 80 | 70 |
| ElastiCache CPU High | 90% | 80% | 70% |
| ElastiCache Memory High | 90% | 80% | 70% |

## Notes

- **SNS Topic**: Create an SNS topic and subscribe your email/Slack for notifications
- **Threshold Override**: Individual threshold overrides take precedence over tier defaults
- **Custom Actions**: Each alarm type can have its own alarm_actions override
- **Evaluation Periods**: Most alarms use 2-3 evaluation periods to avoid false positives
- **Missing Data**: ALB alarms treat missing data as "notBreaching" to avoid alerts during low traffic

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| alarm_actions | List of ARNs to notify when alarm triggers (e.g., SNS topics) | `list(string)` | `[]` | no |
| alb_alarms | ALB alarms configuration | <pre>map(object({<br/>    alb_arn_suffix          = string<br/>    target_group_arn_suffix = optional(string)<br/><br/>    # Thresholds (null = disabled)<br/>    target_5xx_threshold           = optional(number)<br/>    target_response_time_threshold = optional(number)<br/>    unhealthy_host_threshold       = optional(number)<br/>    request_count_threshold        = optional(number)<br/><br/>    # Override actions<br/>    alarm_actions = optional(list(string))<br/>    ok_actions    = optional(list(string))<br/>  }))</pre> | `{}` | no |
| custom_alarms | Custom CloudWatch alarms | <pre>map(object({<br/>    namespace           = string<br/>    metric_name         = string<br/>    dimensions          = optional(map(string), {})<br/>    comparison_operator = string # GreaterThanThreshold, LessThanThreshold, etc.<br/>    threshold           = number<br/>    evaluation_periods  = optional(number, 2)<br/>    period              = optional(number, 300)<br/>    statistic           = optional(string, "Average")<br/>    extended_statistic  = optional(string) # Use instead of statistic for percentiles<br/>    treat_missing_data  = optional(string, "missing")<br/>    description         = optional(string)<br/><br/>    # Override actions<br/>    alarm_actions = optional(list(string))<br/>    ok_actions    = optional(list(string))<br/>  }))</pre> | `{}` | no |
| ec2_alarms | EC2/ASG alarms configuration | <pre>map(object({<br/>    autoscaling_group_name = string<br/><br/>    # Thresholds (null = disabled)<br/>    cpu_high_threshold    = optional(number)<br/>    cpu_low_threshold     = optional(number)<br/>    memory_high_threshold = optional(number) # Requires CloudWatch agent<br/>    disk_high_threshold   = optional(number) # Requires CloudWatch agent<br/><br/>    # Override actions<br/>    alarm_actions = optional(list(string))<br/>    ok_actions    = optional(list(string))<br/>  }))</pre> | `{}` | no |
| elasticache_alarms | ElastiCache alarms configuration | <pre>map(object({<br/>    replication_group_id = string<br/><br/>    # Thresholds (null = disabled)<br/>    cpu_high_threshold         = optional(number)<br/>    memory_high_threshold      = optional(number) # Percentage<br/>    curr_connections_threshold = optional(number)<br/>    evictions_threshold        = optional(number)<br/><br/>    # Override actions<br/>    alarm_actions = optional(list(string))<br/>    ok_actions    = optional(list(string))<br/>  }))</pre> | `{}` | no |
| insufficient_data_actions | List of ARNs to notify when there's insufficient data | `list(string)` | `[]` | no |
| ok_actions | List of ARNs to notify when alarm returns to OK state | `list(string)` | `[]` | no |
| rds_alarms | RDS alarms configuration | <pre>map(object({<br/>    db_cluster_identifier  = optional(string)<br/>    db_instance_identifier = optional(string)<br/><br/>    # Thresholds (null = disabled)<br/>    cpu_high_threshold        = optional(number)<br/>    freeable_memory_threshold = optional(number) # Bytes<br/>    free_storage_threshold    = optional(number) # Bytes<br/>    connections_threshold     = optional(number)<br/>    replica_lag_threshold     = optional(number) # Seconds<br/><br/>    # Override actions<br/>    alarm_actions = optional(list(string))<br/>    ok_actions    = optional(list(string))<br/>  }))</pre> | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| alb_alarm_arns | Map of ALB alarm ARNs |
| all_alarm_arns | List of all alarm ARNs |
| arn | First alarm ARN (for compatibility) |
| config | Resolved configuration summary |
| custom_alarm_arns | Map of custom alarm ARNs |
| ec2_alarm_arns | Map of EC2 alarm ARNs |
| elasticache_alarm_arns | Map of ElastiCache alarm ARNs |
| id | Module identifier |
| name | Module name prefix |
| rds_alarm_arns | Map of RDS alarm ARNs |
<!-- END_TF_DOCS -->
