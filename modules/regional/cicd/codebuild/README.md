# CodeBuild Module

Creates an AWS CodeBuild project with IAM role, CloudWatch log group, and configurable source, cache, VPC, and artifact settings.

## Features

- CodeBuild project with configurable compute type and timeout
- Automatic IAM role with least-privilege policy
- CloudWatch Logs integration with configurable retention
- Optional VPC configuration for private builds
- Optional S3 or local caching
- Docker privileged mode support (ECR push/pull)
- KMS encryption support
- Optional S3 log storage

## Usage

### Basic (with tier)

```hcl
module "codebuild" {
  source = "../../modules/regional/cicd/codebuild"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  source_type = "CODEPIPELINE"
}
```

### With GitHub Source and Docker

```hcl
module "codebuild" {
  source = "../../modules/regional/cicd/codebuild"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  source_type     = "GITHUB"
  source_location = "https://github.com/myorg/myrepo.git"

  environment_variables = [
    {
      name  = "DOCKER_REGISTRY"
      value = "123456789012.dkr.ecr.us-east-1.amazonaws.com"
      type  = "PLAINTEXT"
    }
  ]
}
```

### Enterprise with VPC and S3 Cache

```hcl
module "codebuild" {
  source = "../../modules/regional/cicd/codebuild"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  source_type = "CODEPIPELINE"

  vpc_config = {
    vpc_id             = module.vpc.id
    subnets            = module.vpc.config.private_subnet_ids
    security_group_ids = [module.sg.id]
  }

  cache_type     = "S3"
  cache_location = "my-codebuild-cache-bucket"
  kms_key_arn    = module.kms.arn
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|------|---------|----------|------------|
| Compute Type | SMALL | SMALL | MEDIUM | LARGE |
| Build Timeout | 60 min | 60 min | 120 min | 480 min |
| Privileged Mode | No | Yes | Yes | Yes |
| Concurrent Builds | 1 | 1 | 5 | 20 |
| Log Retention | 7 days | 14 days | 30 days | 90 days |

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
| source_type | Source type | `string` | `"CODEPIPELINE"` | no |
| source_location | Source location/URL | `string` | `null` | no |
| buildspec | Buildspec content or path | `string` | `null` | no |
| build_image | Docker image | `string` | `"aws/codebuild/amazonlinux-x86_64-standard:6.0"` | no |
| build_compute_type | Compute type | `string` | tier default | no |
| build_timeout | Build timeout (min) | `number` | tier default | no |
| queued_timeout | Queue timeout (min) | `number` | tier default | no |
| privileged_mode | Enable privileged mode | `bool` | tier default | no |
| concurrent_build_limit | Max concurrent builds | `number` | tier default | no |
| log_retention_days | Log retention (days) | `number` | tier default | no |
| environment_variables | Build env vars | `list(object)` | `[]` | no |
| vpc_config | VPC configuration | `object` | `null` | no |
| cache_type | Cache type | `string` | `"NO_CACHE"` | no |
| cache_location | S3 cache bucket | `string` | `null` | no |
| kms_key_arn | KMS key ARN | `string` | `null` | no |
| s3_logs_bucket | S3 log bucket | `string` | `null` | no |
| artifact_type | Artifact type | `string` | `"CODEPIPELINE"` | no |
| artifact_location | S3 artifact bucket | `string` | `null` | no |
| bucket_arns | S3 buckets the builds may read and write; with CodePipeline, its artifact bucket | `list(string)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | CodeBuild project ID |
| arn | CodeBuild project ARN |
| name | CodeBuild project name |
| service_role_arn | IAM service role ARN |
| config | Resolved configuration (compute_type, timeouts, log_group, etc.) |
