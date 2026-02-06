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
  source = "../../modules/global/iam/iam-role"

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
  source = "../../modules/global/iam/iam-role"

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
  source = "../../modules/global/iam/iam-role"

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
| tier | Preset tier | `string` | `null` | no |
| description | Role description | `string` | auto | no |
| assume_role_policy | Trust policy JSON | `string` | n/a | yes |
| managed_policy_arns | Managed policy ARNs | `list(string)` | `[]` | no |
| inline_policies | Inline policy name to JSON map | `map(string)` | `{}` | no |
| max_session_duration | Max session in seconds (3600-43200) | `number` | tier default | no |
| force_detach_policies | Force detach on destroy | `bool` | tier default | no |
| permissions_boundary_arn | Permissions boundary ARN | `string` | `null` | no |
| path | IAM path | `string` | `"/"` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | IAM role ID |
| arn | IAM role ARN |
| name | IAM role name |
| unique_id | IAM role unique ID |
| config | Resolved configuration |
