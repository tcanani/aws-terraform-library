# Messaging Stack Composition

Terraform composition that combines SNS, SQS, and EventBridge into a standard event-driven messaging pattern.

## What's Included

- **SNS Topic** for pub/sub messaging (optional)
- **SQS Queue** with optional dead-letter queue (optional)
- **EventBridge** event bus with rules (optional)
- Automatic SNS -> SQS subscription wiring when both are enabled

## Usage

### SNS + SQS (Fan-out Pattern)

```hcl
module "messaging" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/messaging-stack?ref=main"

  name        = "orders"
  environment = "production"
  tier        = "standard"

  create_sns = true
  create_sqs = true

  sqs_subscribe_to_sns = true  # Auto-wire SNS -> SQS
  enable_dlq           = true

  sns_subscriptions = [
    {
      protocol = "email"
      endpoint = "ops@example.com"
    }
  ]
}
```

### EventBridge Only

```hcl
module "messaging" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/messaging-stack?ref=main"

  name        = "events"
  environment = "production"
  tier        = "standard"

  create_sns = false
  create_sqs = false

  create_eventbridge = true
  eventbridge_rules = {
    order_created = {
      description   = "Process new orders"
      event_pattern = jsonencode({
        source      = ["myapp.orders"]
        detail-type = ["OrderCreated"]
      })
      targets = [
        {
          arn = "arn:aws:sqs:us-east-1:123456789012:process-orders"
        }
      ]
    }
  }
}
```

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
| create_eventbridge | Create an EventBridge event bus | `bool` | `false` | no |
| create_sns | Create an SNS topic | `bool` | `true` | no |
| create_sqs | Create an SQS queue | `bool` | `true` | no |
| enable_dlq | Create a dead-letter queue for SQS (overrides tier default) | `bool` | `null` | no |
| eventbridge_rules | Map of EventBridge rules with their targets | <pre>map(object({<br/>    description         = optional(string)<br/>    event_pattern       = optional(string)<br/>    schedule_expression = optional(string)<br/>    state               = optional(string, "ENABLED")<br/>    targets = list(object({<br/>      arn        = string<br/>      input      = optional(string)<br/>      input_path = optional(string)<br/>      role_arn   = optional(string)<br/>    }))<br/>  }))</pre> | `{}` | no |
| sns_subscriptions | List of SNS topic subscriptions | <pre>list(object({<br/>    protocol             = string<br/>    endpoint             = string<br/>    filter_policy        = optional(string)<br/>    raw_message_delivery = optional(bool)<br/>  }))</pre> | `[]` | no |
| sqs_subscribe_to_sns | Auto-subscribe SQS queue to SNS topic (requires both create_sns and create_sqs) | `bool` | `true` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |

## Outputs

| Name | Description |
|------|-------------|
| config | Resolved configuration for this messaging stack |
| eventbridge_bus_arn | EventBridge event bus ARN |
| eventbridge_bus_name | EventBridge event bus name |
| eventbridge_rule_arns | Map of EventBridge rule names to ARNs |
| sns_topic_arn | SNS topic ARN |
| sns_topic_name | SNS topic name |
| sqs_dlq_arn | SQS dead-letter queue ARN |
| sqs_dlq_url | SQS dead-letter queue URL |
| sqs_queue_arn | SQS queue ARN |
| sqs_queue_url | SQS queue URL |
<!-- END_TF_DOCS -->
