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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/dynamodb?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  hash_key = "pk"
}
```

### With Sort Key and GSI

```hcl
module "dynamodb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/dynamodb?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/dynamodb?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/dynamodb?ref=main"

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
| hash_key | Partition key attribute name | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| additional_attributes | Additional attribute definitions (for GSI/LSI keys not in hash/range) | <pre>list(object({<br/>    name = string<br/>    type = string<br/>  }))</pre> | `[]` | no |
| autoscaling_max_read | Maximum read capacity for auto scaling (overrides tier default) | `number` | `null` | no |
| autoscaling_max_write | Maximum write capacity for auto scaling (overrides tier default) | `number` | `null` | no |
| autoscaling_min_read | Minimum read capacity for auto scaling (overrides tier default) | `number` | `null` | no |
| autoscaling_min_write | Minimum write capacity for auto scaling (overrides tier default) | `number` | `null` | no |
| autoscaling_target_value | Target utilization percentage for auto scaling | `number` | `70` | no |
| billing_mode | Billing mode: PAY_PER_REQUEST or PROVISIONED (overrides tier default) | `string` | `null` | no |
| enable_autoscaling | Enable auto scaling for read/write capacity (overrides tier default) | `bool` | `null` | no |
| enable_encryption | Enable server-side encryption (overrides tier default) | `bool` | `null` | no |
| enable_pitr | Enable point-in-time recovery (overrides tier default) | `bool` | `null` | no |
| global_secondary_indexes | List of global secondary indexes | <pre>list(object({<br/>    name               = string<br/>    hash_key           = string<br/>    hash_key_type      = optional(string, "S")<br/>    range_key          = optional(string)<br/>    range_key_type     = optional(string, "S")<br/>    projection_type    = optional(string, "ALL")<br/>    non_key_attributes = optional(list(string), [])<br/>  }))</pre> | `[]` | no |
| hash_key_type | Partition key attribute type: S (String), N (Number), B (Binary) | `string` | `"S"` | no |
| kms_key_arn | KMS key ARN for encryption (null uses AWS owned key) | `string` | `null` | no |
| local_secondary_indexes | List of local secondary indexes | <pre>list(object({<br/>    name               = string<br/>    range_key          = string<br/>    range_key_type     = optional(string, "S")<br/>    projection_type    = optional(string, "ALL")<br/>    non_key_attributes = optional(list(string), [])<br/>  }))</pre> | `[]` | no |
| range_key | Sort key attribute name (optional) | `string` | `null` | no |
| range_key_type | Sort key attribute type: S (String), N (Number), B (Binary) | `string` | `"S"` | no |
| read_capacity | Read capacity units (required for PROVISIONED mode) | `number` | `null` | no |
| replicas | List of region names for global table replicas (enterprise) | `list(string)` | `[]` | no |
| stream_enabled | Enable DynamoDB Streams | `bool` | `false` | no |
| stream_view_type | Stream view type when streams are enabled | `string` | `"NEW_AND_OLD_IMAGES"` | no |
| table_class | DynamoDB table class: STANDARD or STANDARD_INFREQUENT_ACCESS | `string` | `"STANDARD"` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| ttl_attribute | Attribute name for TTL (optional) | `string` | `null` | no |
| write_capacity | Write capacity units (required for PROVISIONED mode) | `number` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | DynamoDB table ARN |
| config | Resolved configuration for this DynamoDB table |
| id | DynamoDB table ID |
| name | DynamoDB table name |
<!-- END_TF_DOCS -->
