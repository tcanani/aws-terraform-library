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
  source = "path/to/compositions/messaging-stack"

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
  source = "path/to/compositions/messaging-stack"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
