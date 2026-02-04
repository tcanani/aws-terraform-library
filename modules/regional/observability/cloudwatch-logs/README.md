# CloudWatch Logs Module

Terraform module for creating Amazon CloudWatch Log Groups with tier-based retention, metric filters, and subscription filters.

## Features

- **Tier-based Configuration**: Preset retention periods for starter (7 days), standard (30 days), and enterprise (90 days)
- **Multiple Log Groups**: Create multiple log groups with individual configurations
- **Metric Filters**: Create custom metrics from log patterns
- **Subscription Filters**: Stream logs to Lambda, Kinesis, or Firehose
- **KMS Encryption**: Optional encryption at rest

## Usage

### Basic (Single Log Group)

```hcl
module "logs" {
  source = "path/to/modules/regional/observability/cloudwatch-logs"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Multiple Log Groups

```hcl
module "logs" {
  source = "path/to/modules/regional/observability/cloudwatch-logs"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  log_groups = {
    application = {
      name_suffix = "app"
    }
    access = {
      name_suffix       = "access"
      retention_in_days = 90
    }
    error = {
      name_suffix       = "error"
      retention_in_days = 365
    }
  }
}
```

### With KMS Encryption

```hcl
module "logs" {
  source = "path/to/modules/regional/observability/cloudwatch-logs"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  kms_key_id = module.kms.key_arn

  log_groups = {
    application = {}
    audit = {
      retention_in_days = 365
      skip_destroy      = true
    }
  }
}
```

### With Metric Filters

```hcl
module "logs" {
  source = "path/to/modules/regional/observability/cloudwatch-logs"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  log_groups = {
    application = {}
  }

  metric_filters = {
    error_count = {
      log_group_key    = "application"
      pattern          = "ERROR"
      metric_namespace = "MyApp"
      metric_name      = "ErrorCount"
      metric_value     = "1"
    }
    latency = {
      log_group_key    = "application"
      pattern          = "[timestamp, requestId, level, latency]"
      metric_namespace = "MyApp"
      metric_name      = "Latency"
      metric_value     = "$latency"
      unit             = "Milliseconds"
    }
  }
}
```

### With Subscription Filter (Lambda)

```hcl
module "logs" {
  source = "path/to/modules/regional/observability/cloudwatch-logs"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  log_groups = {
    application = {}
  }

  subscription_filters = {
    to_lambda = {
      log_group_key   = "application"
      filter_pattern  = "ERROR"
      destination_arn = aws_lambda_function.log_processor.arn
    }
  }
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Retention | 7 days | 30 days | 90 days |

## Valid Retention Values

CloudWatch Logs only accepts specific retention values:
- 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180
- 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653 days
- 0 (never expire)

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
| log_groups | Map of log groups to create | `map(object)` | `{application={}}` | no |
| retention_in_days | Default retention in days | `number` | `null` | no |
| kms_key_id | KMS key ID for encryption | `string` | `null` | no |
| metric_filters | Metric filters to create | `map(object)` | `{}` | no |
| subscription_filters | Subscription filters | `map(object)` | `{}` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| log_groups | Map of log group configurations |
| log_group_names | Map of log group names |
| log_group_arns | Map of log group ARNs |
| id | Primary log group name |
| arn | Primary log group ARN |
| name | Primary log group name |
| metric_filter_ids | Map of metric filter IDs |
| config | Resolved configuration summary |

## Notes

- **Naming**: Log groups are named `/{name}/{environment}/{suffix}`
- **Skip Destroy**: Use `skip_destroy = true` for audit logs that must be retained
- **Subscription Filters**: Lambda destinations require Lambda permission to be invoked by CloudWatch Logs
- **Metric Filters**: Metric dimensions are optional but useful for filtering
