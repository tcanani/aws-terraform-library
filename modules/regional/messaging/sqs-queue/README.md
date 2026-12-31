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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/messaging/sqs-queue?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"
}
```

### Standard Tier (Encryption + DLQ)

```hcl
module "queue" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/messaging/sqs-queue?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/messaging/sqs-queue?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/messaging/sqs-queue?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/messaging/sqs-queue?ref=main"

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

## Notes

- With encryption on, set `create_kms_key = true` (or pass a key that allows them) when other AWS services send messages to the queue. The AWS managed key does not let them use it, and the messages are lost without an error in Terraform
- **FIFO Queues**: Queue name is automatically suffixed with `.fifo` when `fifo_queue = true`
- **Encryption**: When encryption is enabled without a custom KMS key, `alias/aws/sqs` is used
- **DLQ Encryption**: The DLQ inherits the same encryption settings as the main queue
- **Content-based Deduplication**: Only applicable when `fifo_queue = true`
- **Long Polling**: Set `receive_wait_time_seconds > 0` to reduce API calls and costs
- **Redrive Allow Policy**: The DLQ automatically allows the main queue as a source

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
| content_based_deduplication | Enable content-based deduplication for FIFO queues | `bool` | `false` | no |
| create_dlq | Create a dead-letter queue (overrides tier default) | `bool` | `null` | no |
| create_kms_key | Create a customer managed key for the queue instead of using kms_master_key_id. Needed when other AWS services send messages to an encrypted queue | `bool` | `false` | no |
| delay_seconds | Time in seconds that the delivery of all messages in the queue will be delayed (0-900) | `number` | `0` | no |
| dlq_message_retention_seconds | Number of seconds to retain messages in the DLQ | `number` | `1209600` | no |
| enable_encryption | Enable server-side encryption (overrides tier default) | `bool` | `null` | no |
| fifo_queue | Enable FIFO queue (queue name will be suffixed with .fifo) | `bool` | `false` | no |
| kms_master_key_id | KMS key ID for encryption (defaults to alias/aws/sqs when encryption is enabled) | `string` | `null` | no |
| kms_service_principals | AWS services allowed to use the key created by create_kms_key | `list(string)` | <pre>[<br/>  "sns.amazonaws.com",<br/>  "events.amazonaws.com",<br/>  "s3.amazonaws.com"<br/>]</pre> | no |
| max_message_size | Maximum message size in bytes (1024-262144) | `number` | `262144` | no |
| max_receive_count | Number of times a message can be received before being sent to DLQ (overrides tier default) | `number` | `null` | no |
| message_retention_seconds | Number of seconds to retain a message (60-1209600, overrides tier default) | `number` | `null` | no |
| policy | SQS queue policy JSON document | `string` | `null` | no |
| receive_wait_time_seconds | Time for which a ReceiveMessage call will wait for a message to arrive (0-20, long polling) | `number` | `0` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| visibility_timeout_seconds | Visibility timeout for the queue in seconds (0-43200, overrides tier default) | `number` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | SQS queue ARN |
| config | Resolved configuration for this SQS queue |
| dlq_arn | Dead letter queue ARN |
| dlq_id | Dead letter queue ID (URL) |
| dlq_url | Dead letter queue URL |
| id | SQS queue ID (URL) |
| name | SQS queue name |
| url | SQS queue URL |
<!-- END_TF_DOCS -->
