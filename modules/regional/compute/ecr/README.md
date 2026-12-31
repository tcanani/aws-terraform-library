# ECR Module

Creates an ECR repository with lifecycle policy, image scanning, and optional KMS encryption.

## Features

- Image tag mutability control
- Image scanning on push
- AES256 or KMS encryption
- Configurable lifecycle policy
- Optional cross-account repository policy

## Usage

### Basic (with tier)

```hcl
module "ecr" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecr?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Enterprise with KMS Encryption

```hcl
module "ecr" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecr?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  kms_key_arn = module.kms.arn
}
```

### Custom Lifecycle Policy

```hcl
module "ecr" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecr?ref=main"

  name            = "myapp"
  environment     = "production"
  tier            = "standard"
  max_image_count = 50
}
```

### Cross-Account Access

```hcl
module "ecr" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecr?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  repository_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCrossAccountPull"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::111111111111:root"
        }
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability"
        ]
      }
    ]
  })
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Tag Mutability | MUTABLE | IMMUTABLE | IMMUTABLE |
| Scan on Push | No | Yes | Yes |
| Encryption | AES256 | AES256 | KMS |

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
| encryption_type | Encryption type: AES256 or KMS (overrides tier default) | `string` | `null` | no |
| image_tag_mutability | Image tag mutability: MUTABLE or IMMUTABLE (overrides tier default) | `string` | `null` | no |
| kms_key_arn | KMS key ARN for repository encryption (required when encryption_type is KMS) | `string` | `null` | no |
| lifecycle_policy | Custom lifecycle policy JSON (auto-generated if not provided) | `string` | `null` | no |
| max_image_count | Maximum number of images to retain in lifecycle policy | `number` | `30` | no |
| repository_policy | Repository policy JSON for cross-account access (optional) | `string` | `null` | no |
| scan_on_push | Enable image scanning on push (overrides tier default) | `bool` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | ECR repository ARN |
| config | Resolved configuration for this ECR repository |
| id | ECR repository ID |
| name | ECR repository name |
<!-- END_TF_DOCS -->
