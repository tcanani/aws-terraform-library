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
  source = "path/to/modules/regional/observability/cloudwatch-alarms"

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
  source = "path/to/modules/regional/observability/cloudwatch-alarms"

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
  source = "path/to/modules/regional/observability/cloudwatch-alarms"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix for all resources | `string` | n/a | yes |
| environment | Environment name | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| alarm_actions | ARNs to notify on alarm | `list(string)` | `[]` | no |
| ok_actions | ARNs to notify on OK | `list(string)` | `[]` | no |
| insufficient_data_actions | ARNs for insufficient data | `list(string)` | `[]` | no |
| alb_alarms | ALB alarms configuration | `map(object)` | `{}` | no |
| ec2_alarms | EC2/ASG alarms configuration | `map(object)` | `{}` | no |
| rds_alarms | RDS alarms configuration | `map(object)` | `{}` | no |
| elasticache_alarms | ElastiCache alarms configuration | `map(object)` | `{}` | no |
| custom_alarms | Custom CloudWatch alarms | `map(object)` | `{}` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| alb_alarm_arns | Map of ALB alarm ARNs |
| ec2_alarm_arns | Map of EC2 alarm ARNs |
| rds_alarm_arns | Map of RDS alarm ARNs |
| elasticache_alarm_arns | Map of ElastiCache alarm ARNs |
| custom_alarm_arns | Map of custom alarm ARNs |
| all_alarm_arns | List of all alarm ARNs |
| config | Resolved configuration summary |

## Notes

- **SNS Topic**: Create an SNS topic and subscribe your email/Slack for notifications
- **Threshold Override**: Individual threshold overrides take precedence over tier defaults
- **Custom Actions**: Each alarm type can have its own alarm_actions override
- **Evaluation Periods**: Most alarms use 2-3 evaluation periods to avoid false positives
- **Missing Data**: ALB alarms treat missing data as "notBreaching" to avoid alerts during low traffic
