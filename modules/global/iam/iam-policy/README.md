# IAM Policy Module

Creates a reusable IAM managed policy with a JSON policy document, configurable path, and standard tagging.

## Features

- Custom JSON policy document
- Configurable IAM path
- Tier-aware defaults
- Standard tagging with project metadata
- Output of policy ARN for attachment to roles, users, and groups

## Usage

### Basic (with tier)

```hcl
module "iam_policy" {
  source = "../../modules/global/iam/iam-policy"

  name        = "myapp-s3-read"
  environment = "production"
  tier        = "standard"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:ListBucket"]
        Resource = [
          "arn:aws:s3:::my-bucket",
          "arn:aws:s3:::my-bucket/*"
        ]
      }
    ]
  })
}
```

### Advanced (custom path and description)

```hcl
module "deploy_policy" {
  source = "../../modules/global/iam/iam-policy"

  name        = "myapp-deploy"
  environment = "production"

  description = "Policy for CI/CD pipeline deployments"
  path        = "/ci-cd/"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecs:UpdateService",
          "ecs:DescribeServices",
          "ecs:DescribeTaskDefinition",
          "ecs:RegisterTaskDefinition"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Team = "devops"
  }
}
```

### Used with IAM Role Module

```hcl
module "custom_policy" {
  source = "../../modules/global/iam/iam-policy"

  name        = "myapp-custom"
  environment = "production"
  tier        = "standard"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["dynamodb:GetItem", "dynamodb:PutItem"]
        Resource = "arn:aws:dynamodb:us-east-1:123456789012:table/my-table"
      }
    ]
  })
}

module "app_role" {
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
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  managed_policy_arns = [
    module.custom_policy.arn
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Path | `/` | `/` | `/` |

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
| description | Policy description | `string` | auto | no |
| policy | Policy JSON document | `string` | n/a | yes |
| path | IAM path | `string` | `"/"` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | IAM policy ID |
| arn | IAM policy ARN |
| name | IAM policy name |
| policy_id | IAM policy unique ID |
| config | Resolved configuration |
