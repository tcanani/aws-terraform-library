# SQS Queue Module

Terraform module for creating Amazon SQS queues with tier-based configuration, supporting encryption, FIFO queues, dead-letter queues, and custom policies.

## Features

- **Tier-based Configuration**: Preset configurations for starter, standard, and enterprise tiers
- **Encryption**: Server-side encryption with KMS (automatic key or custom)
- **FIFO Queues**: Optional FIFO ordering with content-based deduplication
- **Dead Letter Queue**: Automatic DLQ creation with redrive policy
- **Queue Policy**: Optional custom access policy
- **Long Polling**: Configurable receive wait time for cost optimization

## Usage

### Basic (Starter Tier)

```hcl
module "queue" {
  source = "path/to/modules/regional/messaging/sqs-queue"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"
}
```

### Standard Tier (Encryption + DLQ)

```hcl
module "queue" {
  source = "path/to/modules/regional/messaging/sqs-queue"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"

  # Enable long polling
  receive_wait_time_seconds = 20
}
```

### Enterprise Tier (Full Features)

```hcl
module "queue" {
  source = "path/to/modules/regional/messaging/sqs-queue"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  # Custom KMS key
  kms_master_key_id = module.kms.key_arn

  # Long polling for cost optimization
  receive_wait_time_seconds = 20
}
```

### FIFO Queue with Custom DLQ Settings

```hcl
module "order_queue" {
  source = "path/to/modules/regional/messaging/sqs-queue"

  name        = "myapp-orders"
  environment = "production"
  tier        = "standard"

  fifo_queue                  = true
  content_based_deduplication = true

  # Custom DLQ settings
  max_receive_count             = 10
  dlq_message_retention_seconds = 1209600  # 14 days
}
```

### Custom Configuration (No Tier)

```hcl
module "queue" {
  source = "path/to/modules/regional/messaging/sqs-queue"

  name        = "myapp-events"
  environment = "production"

  # Custom settings
  enable_encryption          = true
  message_retention_seconds  = 604800    # 7 days
  visibility_timeout_seconds = 300       # 5 minutes
  delay_seconds              = 10
  receive_wait_time_seconds  = 20

  # DLQ with custom receive count
  create_dlq        = true
  max_receive_count = 3
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| KMS Encryption | No | Yes | Yes |
| Message Retention | 4 days | 14 days | 14 days |
| Create DLQ | No | Yes | Yes |
| Max Receive Count | 3 | 5 | 5 |
| Visibility Timeout | 30s | 60s | 120s |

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
| fifo_queue | Enable FIFO queue | `bool` | `false` | no |
| content_based_deduplication | Enable content-based deduplication (FIFO only) | `bool` | `false` | no |
| enable_encryption | Enable server-side encryption | `bool` | `null` | no |
| kms_master_key_id | KMS key ID for encryption | `string` | `null` | no |
| create_kms_key | Create a customer managed key for the queue | `bool` | `false` | no |
| kms_service_principals | AWS services allowed to use that key | `list(string)` | `["sns.amazonaws.com", "events.amazonaws.com", "s3.amazonaws.com"]` | no |
| message_retention_seconds | Message retention period (60-1209600) | `number` | `null` | no |
| visibility_timeout_seconds | Visibility timeout (0-43200) | `number` | `null` | no |
| delay_seconds | Delivery delay (0-900) | `number` | `0` | no |
| max_message_size | Max message size in bytes (1024-262144) | `number` | `262144` | no |
| receive_wait_time_seconds | Long polling wait time (0-20) | `number` | `0` | no |
| create_dlq | Create a dead-letter queue | `bool` | `null` | no |
| max_receive_count | Max receives before DLQ | `number` | `null` | no |
| dlq_message_retention_seconds | DLQ message retention | `number` | `1209600` | no |
| policy | Queue policy JSON | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | SQS queue ID (URL) |
| arn | SQS queue ARN |
| name | SQS queue name |
| url | SQS queue URL |
| dlq_id | Dead letter queue ID (null if DLQ not created) |
| dlq_arn | Dead letter queue ARN (null if DLQ not created) |
| dlq_url | Dead letter queue URL (null if DLQ not created) |
| config | Resolved configuration summary |

## Notes

- With encryption on, set `create_kms_key = true` (or pass a key that allows them) when other AWS services send messages to the queue. The AWS managed key does not let them use it, and the messages are lost without an error in Terraform
- **FIFO Queues**: Queue name is automatically suffixed with `.fifo` when `fifo_queue = true`
- **Encryption**: When encryption is enabled without a custom KMS key, `alias/aws/sqs` is used
- **DLQ Encryption**: The DLQ inherits the same encryption settings as the main queue
- **Content-based Deduplication**: Only applicable when `fifo_queue = true`
- **Long Polling**: Set `receive_wait_time_seconds > 0` to reduce API calls and costs
- **Redrive Allow Policy**: The DLQ automatically allows the main queue as a source
