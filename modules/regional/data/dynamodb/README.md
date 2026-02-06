# DynamoDB Module

Creates an AWS DynamoDB table with configurable billing mode, encryption, auto scaling, secondary indexes, global table replicas, streams, and TTL.

## Features

- Pay-per-request or provisioned billing
- Point-in-time recovery (Standard/Enterprise)
- Server-side encryption (AWS managed or CMK)
- Auto scaling for read/write capacity
- Global and local secondary indexes
- Global table replicas (Enterprise)
- DynamoDB Streams
- TTL support
- Table class selection (Standard / Infrequent Access)

## Usage

### Basic (with tier)

```hcl
module "dynamodb" {
  source = "../../modules/regional/data/dynamodb"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  hash_key = "pk"
}
```

### With Sort Key and GSI

```hcl
module "dynamodb" {
  source = "../../modules/regional/data/dynamodb"

  name        = "myapp-orders"
  environment = "production"
  tier        = "standard"

  hash_key  = "pk"
  range_key = "sk"

  global_secondary_indexes = [
    {
      name     = "gsi-status"
      hash_key = "status"
      range_key = "created_at"
      range_key_type = "N"
    }
  ]

  additional_attributes = [
    { name = "status", type = "S" },
    { name = "created_at", type = "N" }
  ]
}
```

### Enterprise with Global Table

```hcl
module "dynamodb" {
  source = "../../modules/regional/data/dynamodb"

  name        = "myapp-global"
  environment = "production"
  tier        = "enterprise"

  hash_key  = "pk"
  range_key = "sk"

  kms_key_arn    = module.kms.arn
  stream_enabled = true
  replicas       = ["eu-west-1", "ap-southeast-1"]
}
```

### With TTL and Streams

```hcl
module "dynamodb" {
  source = "../../modules/regional/data/dynamodb"

  name        = "myapp-sessions"
  environment = "production"
  tier        = "starter"

  hash_key      = "session_id"
  ttl_attribute = "expires_at"

  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Billing Mode | PAY_PER_REQUEST | PROVISIONED | PROVISIONED |
| PITR | No | Yes | Yes |
| Encryption | AWS Owned | AWS Managed | CMK |
| Auto Scaling | No | 5-100 | 10-1000 |
| Global Tables | No | No | Yes |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| hash_key | Partition key name | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| hash_key_type | Partition key type | `string` | `"S"` | no |
| range_key | Sort key name | `string` | `null` | no |
| range_key_type | Sort key type | `string` | `"S"` | no |
| billing_mode | PAY_PER_REQUEST or PROVISIONED | `string` | tier default | no |
| read_capacity | Read capacity units | `number` | `null` | no |
| write_capacity | Write capacity units | `number` | `null` | no |
| enable_pitr | Point-in-time recovery | `bool` | tier default | no |
| enable_encryption | Server-side encryption | `bool` | tier default | no |
| kms_key_arn | KMS key for encryption | `string` | `null` | no |
| enable_autoscaling | Auto scaling | `bool` | tier default | no |
| autoscaling_min_read | Min read capacity | `number` | tier default | no |
| autoscaling_max_read | Max read capacity | `number` | tier default | no |
| autoscaling_min_write | Min write capacity | `number` | tier default | no |
| autoscaling_max_write | Max write capacity | `number` | tier default | no |
| autoscaling_target_value | Target utilization % | `number` | `70` | no |
| global_secondary_indexes | GSI definitions | `list(object)` | `[]` | no |
| local_secondary_indexes | LSI definitions | `list(object)` | `[]` | no |
| replicas | Global table regions | `list(string)` | `[]` | no |
| additional_attributes | Extra attributes | `list(object)` | `[]` | no |
| ttl_attribute | TTL attribute name | `string` | `null` | no |
| stream_enabled | Enable streams | `bool` | `false` | no |
| stream_view_type | Stream view type | `string` | `"NEW_AND_OLD_IMAGES"` | no |
| table_class | Table class | `string` | `"STANDARD"` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | DynamoDB table ID |
| arn | DynamoDB table ARN |
| name | DynamoDB table name |
| config | Resolved configuration (hash_key, range_key, billing_mode, stream_arn) |
