# Step Functions Module

Creates an AWS Step Functions state machine with optional IAM execution role, CloudWatch logging, X-Ray tracing, and KMS encryption.

## Features

- STANDARD and EXPRESS state machine types
- Automatic IAM execution role creation (or bring your own)
- CloudWatch logging with tier-based level and retention
- X-Ray tracing (Enterprise tier)
- KMS encryption support
- Flexible policy attachment for service integrations
- Version publishing support

## Usage

### Basic (with tier)

```hcl
module "step_functions" {
  source = "../../modules/regional/compute/step-functions"

  name        = "order-processor"
  environment = "production"
  tier        = "standard"

  definition = jsonencode({
    Comment = "Order processing workflow"
    StartAt = "ProcessOrder"
    States = {
      ProcessOrder = {
        Type     = "Task"
        Resource = "arn:aws:lambda:us-east-1:123456789012:function:process-order"
        End      = true
      }
    }
  })
}
```

### With Lambda Integration Policies

```hcl
module "step_functions" {
  source = "../../modules/regional/compute/step-functions"

  name        = "data-pipeline"
  environment = "production"
  tier        = "enterprise"

  definition = file("${path.module}/state-machine.asl.json")

  additional_policy_arns = [
    "arn:aws:iam::aws:policy/AWSLambda_FullAccess",
    "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess",
  ]

  kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/abc-123"
}
```

### EXPRESS Type (High Volume)

```hcl
module "step_functions" {
  source = "../../modules/regional/compute/step-functions"

  name        = "event-processor"
  environment = "production"
  tier        = "starter"

  definition = jsonencode({
    Comment = "High-volume event processing"
    StartAt = "Transform"
    States = {
      Transform = {
        Type     = "Task"
        Resource = "arn:aws:lambda:us-east-1:123456789012:function:transform"
        End      = true
      }
    }
  })
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Type | EXPRESS | EXPRESS | STANDARD | STANDARD |
| Logging Level | OFF | ERROR | ALL | ALL |
| Execution Data in Logs | No | No | No | Yes |
| Log Retention | 7 days | 14 days | 30 days | 90 days |
| X-Ray Tracing | No | No | No | Yes |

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
| definition | ASL definition (JSON string) | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| description | State machine description | `string` | auto | no |
| type | STANDARD or EXPRESS | `string` | tier default | no |
| publish | Publish a version | `bool` | `false` | no |
| execution_role_arn | Existing IAM role ARN | `string` | `null` | no |
| additional_policy_arns | Extra IAM policy ARNs | `list(string)` | `[]` | no |
| logging_level | ALL, ERROR, FATAL, OFF | `string` | tier default | no |
| include_execution_data | Include data in logs | `bool` | tier default | no |
| log_retention_days | Log retention in days | `number` | tier default | no |
| tracing_enabled | Enable X-Ray | `bool` | tier default | no |
| kms_key_arn | KMS key ARN | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | State machine ID |
| arn | State machine ARN |
| name | State machine name |
| config | Resolved config (type, execution_role_arn, log_group_name, logging_level, tracing_enabled, status, version_arn) |
