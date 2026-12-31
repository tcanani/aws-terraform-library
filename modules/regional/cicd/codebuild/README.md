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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/cicd/codebuild?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  source_type = "CODEPIPELINE"
}
```

### With GitHub Source and Docker

```hcl
module "codebuild" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/cicd/codebuild?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/cicd/codebuild?ref=main"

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
| artifact_location | S3 bucket for artifacts (when artifact_type is S3) | `string` | `null` | no |
| artifact_type | Artifact type (CODEPIPELINE, S3, NO_ARTIFACTS) | `string` | `"CODEPIPELINE"` | no |
| bucket_arns | ARNs of the S3 buckets that the builds may read and write. With CodePipeline, pass its artifact bucket | `list(string)` | `[]` | no |
| build_compute_type | Compute type for the build environment (overrides tier default) | `string` | `null` | no |
| build_image | Docker image for the build environment | `string` | `"aws/codebuild/amazonlinux-x86_64-standard:6.0"` | no |
| build_timeout | Build timeout in minutes (overrides tier default) | `number` | `null` | no |
| buildspec | Buildspec content or file path | `string` | `null` | no |
| cache_location | S3 bucket for cache (when cache_type is S3) | `string` | `null` | no |
| cache_type | Cache type (NO_CACHE, S3, LOCAL) | `string` | `"NO_CACHE"` | no |
| concurrent_build_limit | Maximum number of concurrent builds (overrides tier default) | `number` | `null` | no |
| environment_variables | Build environment variables | <pre>list(object({<br/>    name  = string<br/>    value = string<br/>    type  = string<br/>  }))</pre> | `[]` | no |
| kms_key_arn | KMS key ARN for encryption | `string` | `null` | no |
| log_retention_days | CloudWatch log retention in days (overrides tier default) | `number` | `null` | no |
| privileged_mode | Enable privileged mode for Docker builds (overrides tier default) | `bool` | `null` | no |
| queued_timeout | Queued timeout in minutes (overrides tier default) | `number` | `null` | no |
| s3_logs_bucket | S3 bucket for build logs | `string` | `null` | no |
| source_location | Source repository location/URL | `string` | `null` | no |
| source_type | Source type (CODEPIPELINE, CODECOMMIT, GITHUB, S3, etc.) | `string` | `"CODEPIPELINE"` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| vpc_config | VPC configuration for private builds | <pre>object({<br/>    vpc_id             = string<br/>    subnets            = list(string)<br/>    security_group_ids = list(string)<br/>  })</pre> | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | CodeBuild project ARN |
| config | Resolved configuration for this CodeBuild project |
| id | CodeBuild project ID |
| name | CodeBuild project name |
| service_role_arn | CodeBuild IAM service role ARN |
<!-- END_TF_DOCS -->
