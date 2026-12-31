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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/observability/cloudwatch-logs?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Multiple Log Groups

```hcl
module "logs" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/observability/cloudwatch-logs?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/observability/cloudwatch-logs?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/observability/cloudwatch-logs?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/observability/cloudwatch-logs?ref=main"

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

## Notes

- **Naming**: Log groups are named `/{name}/{environment}/{suffix}`
- **Skip Destroy**: Use `skip_destroy = true` for audit logs that must be retained
- **Subscription Filters**: Lambda destinations require Lambda permission to be invoked by CloudWatch Logs
- **Metric Filters**: Metric dimensions are optional but useful for filtering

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
| kms_key_id | Default KMS key ID for encryption (applied to all log groups) | `string` | `null` | no |
| log_groups | Map of log groups to create | <pre>map(object({<br/>    name_suffix       = optional(string)      # Suffix to add to base name<br/>    retention_in_days = optional(number)      # Overrides tier default<br/>    kms_key_id        = optional(string)      # KMS key for encryption<br/>    skip_destroy      = optional(bool, false) # Protect from accidental deletion<br/>    tags              = optional(map(string), {})<br/>  }))</pre> | <pre>{<br/>  "application": {}<br/>}</pre> | no |
| metric_filters | Metric filters to create across log groups | <pre>map(object({<br/>    log_group_key    = string # Key from log_groups map<br/>    pattern          = string<br/>    metric_namespace = string<br/>    metric_name      = string<br/>    metric_value     = optional(string, "1")<br/>    default_value    = optional(string)<br/>    dimensions       = optional(map(string), {})<br/>    unit             = optional(string)<br/>  }))</pre> | `{}` | no |
| retention_in_days | Default log retention in days (overrides tier default) | `number` | `null` | no |
| subscription_filters | Subscription filters for log streaming | <pre>map(object({<br/>    log_group_key   = string               # Key from log_groups map<br/>    filter_pattern  = optional(string, "") # Empty = all logs<br/>    destination_arn = string               # Lambda, Kinesis, or Firehose ARN<br/>    role_arn        = optional(string)     # Required for Kinesis<br/>    distribution    = optional(string, "ByLogStream")<br/>  }))</pre> | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Primary log group ARN |
| config | Resolved configuration |
| id | Primary log group name |
| log_group_arns | Map of log group ARNs |
| log_group_names | Map of log group names |
| log_groups | Map of log group configurations |
| metric_filter_ids | Map of metric filter IDs |
| name | Primary log group name |
<!-- END_TF_DOCS -->
