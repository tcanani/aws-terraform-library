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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/step-functions?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/step-functions?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/step-functions?ref=main"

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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| definition | State machine definition in Amazon States Language (JSON string). Use jsonencode() or file(). | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| additional_policy_arns | List of IAM policy ARNs to attach to the execution role (only when role is created by module) | `list(string)` | `[]` | no |
| execution_role_arn | ARN of an existing IAM execution role (creates one if null) | `string` | `null` | no |
| include_execution_data | Whether to include execution data in logs (overrides tier default) | `bool` | `null` | no |
| kms_key_arn | KMS key ARN for state machine encryption | `string` | `null` | no |
| log_retention_days | CloudWatch log group retention in days (overrides tier default) | `number` | `null` | no |
| logging_level | Logging level: ALL, ERROR, FATAL, or OFF (overrides tier default) | `string` | `null` | no |
| publish | Whether to publish a version of the state machine | `bool` | `false` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |
| tracing_enabled | Enable X-Ray tracing (overrides tier default) | `bool` | `null` | no |
| type | State machine type: STANDARD or EXPRESS (overrides tier default) | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | State machine ARN |
| config | Resolved configuration for this state machine |
| id | State machine ID |
| name | State machine name |
<!-- END_TF_DOCS -->
