# EventBridge Module

Terraform module for creating Amazon EventBridge event buses, rules, and targets with tier-based configuration, supporting custom buses, scheduled rules, event pattern matching, and cross-account access.

## Features

- **Tier-based Configuration**: Preset configurations for starter, standard, and enterprise tiers
- **Custom Event Bus**: Optional dedicated event bus (default bus used for starter tier)
- **Event Rules**: Flexible rules with event patterns or schedule expressions
- **Event Targets**: Multiple targets per rule with optional input transformation
- **Cross-Account Access**: Allow other AWS accounts to put events on the bus
- **IAM Integration**: Role-based target invocation support

## Usage

### Basic (Starter Tier - Default Bus)

```hcl
module "events" {
  source = "path/to/modules/regional/messaging/eventbridge"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  rules = {
    ec2_state_change = {
      description   = "Capture EC2 instance state changes"
      event_pattern = jsonencode({
        source      = ["aws.ec2"]
        detail-type = ["EC2 Instance State-change Notification"]
      })
      targets = [
        {
          arn = module.notifications.arn
        }
      ]
    }
  }
}
```

### Standard Tier (Custom Bus + Scheduled Rules)

```hcl
module "events" {
  source = "path/to/modules/regional/messaging/eventbridge"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"

  rules = {
    daily_cleanup = {
      description         = "Run daily cleanup at midnight UTC"
      schedule_expression = "cron(0 0 * * ? *)"
      targets = [
        {
          arn      = module.cleanup_lambda.arn
          role_arn = aws_iam_role.eventbridge_invoke.arn
        }
      ]
    }
    order_events = {
      description   = "Process order events"
      event_pattern = jsonencode({
        source      = ["myapp.orders"]
        detail-type = ["OrderCreated", "OrderUpdated"]
      })
      targets = [
        {
          arn        = module.order_queue.arn
          input_path = "$.detail"
        }
      ]
    }
  }
}
```

### Enterprise Tier (Cross-Account + Multiple Targets)

```hcl
module "events" {
  source = "path/to/modules/regional/messaging/eventbridge"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  # Cross-account access
  cross_account_ids = [
    "111111111111",  # Staging account
    "222222222222",  # Analytics account
  ]

  rules = {
    payment_events = {
      description   = "Process payment events"
      event_pattern = jsonencode({
        source      = ["myapp.payments"]
        detail-type = ["PaymentCompleted", "PaymentFailed"]
      })
      targets = [
        {
          arn      = module.payment_queue.arn
          role_arn = aws_iam_role.eventbridge_sqs.arn
        },
        {
          arn   = module.audit_topic.arn
          input = jsonencode({ source = "eventbridge", type = "payment" })
        }
      ]
    }
    hourly_report = {
      description         = "Generate hourly analytics report"
      schedule_expression = "rate(1 hour)"
      targets = [
        {
          arn      = module.report_lambda.arn
          role_arn = aws_iam_role.eventbridge_invoke.arn
        }
      ]
    }
  }
}
```

### Custom Configuration (No Tier)

```hcl
module "events" {
  source = "path/to/modules/regional/messaging/eventbridge"

  name        = "myapp"
  environment = "production"

  create_custom_bus = true

  rules = {
    s3_uploads = {
      description   = "React to S3 object uploads"
      event_pattern = jsonencode({
        source      = ["aws.s3"]
        detail-type = ["Object Created"]
        detail = {
          bucket = { name = ["myapp-uploads"] }
        }
      })
      targets = [
        {
          arn      = module.processor_lambda.arn
          role_arn = aws_iam_role.eventbridge_invoke.arn
        }
      ]
    }
  }
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Custom Event Bus | No | Yes | Yes |
| Cross-Account Access | No | No | Yes |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix for all resources | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| tier | Preset tier (starter/standard/enterprise) | `string` | `null` | no |
| create_custom_bus | Create a custom event bus | `bool` | `null` | no |
| rules | Map of EventBridge rules with targets | `map(object)` | `{}` | no |
| enable_cross_account | Enable cross-account access | `bool` | `null` | no |
| cross_account_ids | AWS account IDs allowed to put events | `list(string)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Event bus name (custom or 'default') |
| arn | Event bus ARN (null if using default bus) |
| name | Event bus name |
| rule_arns | Map of rule names to ARNs |
| config | Resolved configuration summary |

## Notes

- **Default Bus**: When `create_custom_bus = false` (starter tier), rules target the AWS default event bus
- **Custom Bus**: Standard and enterprise tiers create a dedicated bus named `{name}-{environment}`
- **Schedule Expressions**: Use `cron()` or `rate()` syntax for time-based rules. AWS only runs scheduled rules on the default event bus, so the module creates them there even when it also creates a custom bus
- **Cross-Account**: Requires a custom bus; cannot be enabled on the default bus
- **Event Patterns**: Must be valid JSON; use `jsonencode()` for readability
- **Multiple Targets**: Each rule supports multiple targets with independent input transformations
