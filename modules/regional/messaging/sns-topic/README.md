# SNS Topic Module

Terraform module for creating Amazon SNS topics with tier-based configuration, supporting encryption, FIFO topics, subscriptions, and custom policies.

## Features

- **Tier-based Configuration**: Preset configurations for starter, standard, and enterprise tiers
- **Encryption**: Server-side encryption with KMS (automatic key or custom)
- **FIFO Topics**: Optional FIFO ordering with content-based deduplication
- **Subscriptions**: Flexible subscription management with filter policies
- **Topic Policy**: Optional custom access policy
- **Delivery Policy**: Configurable delivery retry policy

## Usage

### Basic (Starter Tier)

```hcl
module "notifications" {
  source = "path/to/modules/regional/messaging/sns-topic"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"
}
```

### Standard Tier (With Encryption)

```hcl
module "notifications" {
  source = "path/to/modules/regional/messaging/sns-topic"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"

  display_name = "MyApp Notifications"

  subscriptions = [
    {
      protocol = "email"
      endpoint = "team@example.com"
    },
    {
      protocol = "sqs"
      endpoint = module.queue.arn
    }
  ]
}
```

### Enterprise Tier (Custom KMS + Filter Policies)

```hcl
module "notifications" {
  source = "path/to/modules/regional/messaging/sns-topic"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  display_name      = "MyApp Production Alerts"
  kms_master_key_id = module.kms.key_arn

  subscriptions = [
    {
      protocol             = "sqs"
      endpoint             = module.critical_queue.arn
      raw_message_delivery = true
      filter_policy        = jsonencode({ severity = ["CRITICAL"] })
    },
    {
      protocol             = "sqs"
      endpoint             = module.warning_queue.arn
      raw_message_delivery = true
      filter_policy        = jsonencode({ severity = ["WARNING"] })
    },
    {
      protocol = "email"
      endpoint = "oncall@example.com"
      filter_policy = jsonencode({ severity = ["CRITICAL"] })
    }
  ]
}
```

### FIFO Topic

```hcl
module "order_events" {
  source = "path/to/modules/regional/messaging/sns-topic"

  name        = "myapp-orders"
  environment = "production"
  tier        = "standard"

  fifo_topic                  = true
  content_based_deduplication = true

  subscriptions = [
    {
      protocol = "sqs"
      endpoint = module.order_processor.arn
    }
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| KMS Encryption | No | Yes | Yes |
| FIFO Topic | No | No | No |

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
| display_name | Display name for the SNS topic | `string` | `null` | no |
| fifo_topic | Enable FIFO topic | `bool` | `false` | no |
| content_based_deduplication | Enable content-based deduplication (FIFO only) | `bool` | `false` | no |
| enable_encryption | Enable server-side encryption | `bool` | `null` | no |
| kms_master_key_id | KMS key ID for encryption | `string` | `null` | no |
| create_kms_key | Create a customer managed key for the topic | `bool` | `false` | no |
| kms_service_principals | AWS services allowed to use that key | `list(string)` | `["cloudwatch.amazonaws.com", "events.amazonaws.com"]` | no |
| delivery_policy | SNS delivery policy JSON | `string` | `null` | no |
| policy | SNS topic policy JSON | `string` | `null` | no |
| subscriptions | List of topic subscriptions | `list(object)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | SNS topic ID |
| arn | SNS topic ARN |
| name | SNS topic name |
| subscriptions | Map of subscription protocol-index to ARN |
| config | Resolved configuration summary |

## Notes

- With encryption on, set `create_kms_key = true` (or pass a key that allows them) when other AWS services send messages to the topic. The AWS managed key does not let them use it, and the messages are lost without an error in Terraform
- **FIFO Topics**: Topic name is automatically suffixed with `.fifo` when `fifo_topic = true`
- **Encryption**: When encryption is enabled without a custom KMS key, `alias/aws/sns` is used
- **Content-based Deduplication**: Only applicable when `fifo_topic = true`
- **Filter Policies**: Allow subscribers to receive only a subset of messages
