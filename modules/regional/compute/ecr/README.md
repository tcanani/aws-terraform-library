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
  source = "../../modules/regional/compute/ecr"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Enterprise with KMS Encryption

```hcl
module "ecr" {
  source = "../../modules/regional/compute/ecr"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  kms_key_arn = module.kms.arn
}
```

### Custom Lifecycle Policy

```hcl
module "ecr" {
  source = "../../modules/regional/compute/ecr"

  name            = "myapp"
  environment     = "production"
  tier            = "standard"
  max_image_count = 50
}
```

### Cross-Account Access

```hcl
module "ecr" {
  source = "../../modules/regional/compute/ecr"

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
| image_tag_mutability | MUTABLE or IMMUTABLE | `string` | tier default | no |
| scan_on_push | Enable scan on push | `bool` | tier default | no |
| encryption_type | AES256 or KMS | `string` | tier default | no |
| kms_key_arn | KMS key ARN for encryption | `string` | `null` | no |
| max_image_count | Max images in lifecycle | `number` | `30` | no |
| lifecycle_policy | Custom lifecycle policy JSON | `string` | `null` | no |
| repository_policy | Repository policy JSON | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | ECR repository registry ID |
| arn | ECR repository ARN |
| name | ECR repository name |
| config | Resolved configuration (repository_url, registry_id) |
