# IAM Role Module

Creates a reusable IAM role with managed and inline policy attachments, configurable trust relationships, and tier-based session duration defaults.

## Features

- Configurable assume role trust policy
- Managed policy attachments via for_each
- Inline policies via for_each
- Tier-based session duration defaults
- Permissions boundary support
- Configurable IAM path
- Force detach policies control

## Usage

### Basic (with tier)

```hcl
module "iam_role" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/iam-role?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  ]
}
```

### Advanced (custom configuration)

```hcl
module "lambda_role" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/iam-role?ref=main"

  name        = "myapp-lambda"
  environment = "production"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  description          = "Lambda execution role for myapp"
  max_session_duration = 7200
  path                 = "/service-roles/"
  permissions_boundary_arn = "arn:aws:iam::123456789012:policy/boundary"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole",
    "arn:aws:iam::aws:policy/AmazonDynamoDBReadOnlyAccess"
  ]

  inline_policies = {
    s3-access = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["s3:GetObject", "s3:PutObject"]
          Resource = "arn:aws:s3:::my-bucket/*"
        }
      ]
    })
    sqs-access = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["sqs:SendMessage", "sqs:ReceiveMessage"]
          Resource = "arn:aws:sqs:us-east-1:123456789012:my-queue"
        }
      ]
    })
  }

  tags = {
    Team = "platform"
  }
}
```

### Enterprise (long sessions, strict detach)

```hcl
module "admin_role" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/iam-role?ref=main"

  name        = "myapp-admin"
  environment = "production"
  tier        = "enterprise"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::123456789012:root"
        }
        Condition = {
          Bool = {
            "aws:MultiFactorAuthPresent" = "true"
          }
        }
      }
    ]
  })

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AdministratorAccess"
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Max Session Duration | 3600s (1h) | 7200s (2h) | 43200s (12h) |
| Force Detach Policies | Yes | Yes | No |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| assume_role_policy | JSON policy document for the assume role trust relationship | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| description | Description of the IAM role | `string` | `null` | no |
| force_detach_policies | Whether to force detach policies before destroying the role (overrides tier default) | `bool` | `null` | no |
| inline_policies | Map of inline policy names to JSON policy documents | `map(string)` | `{}` | no |
| managed_policy_arns | List of managed IAM policy ARNs to attach to the role | `list(string)` | `[]` | no |
| max_session_duration | Maximum session duration in seconds (overrides tier default) | `number` | `null` | no |
| path | Path for the IAM role | `string` | `"/"` | no |
| permissions_boundary_arn | ARN of the permissions boundary policy to attach to the role | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | IAM role ARN |
| config | Resolved configuration for this IAM role |
| id | IAM role ID |
| name | IAM role name |
| unique_id | IAM role unique ID |
<!-- END_TF_DOCS -->
