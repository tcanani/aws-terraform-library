# CodePipeline Module

Creates an AWS CodePipeline with IAM role, optional S3 artifact bucket, and configurable stages for CI/CD workflows.

## Features

- V2 pipeline with QUEUED execution mode
- Automatic S3 artifact bucket with versioning and encryption
- Public access block on artifact bucket
- Flexible stage and action configuration
- CodeStar Connections support for GitHub/Bitbucket
- KMS encryption support
- Conditional creation via `enabled` flag

## Usage

### Basic (with tier)

```hcl
module "codepipeline" {
  source = "../../modules/regional/cicd/codepipeline"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  stages = [
    {
      name = "Source"
      actions = [
        {
          name          = "Source"
          category      = "Source"
          owner         = "AWS"
          provider      = "CodeStarSourceConnection"
          version       = "1"
          configuration = {
            ConnectionArn    = "arn:aws:codestar-connections:us-east-1:123456789012:connection/abc-123"
            FullRepositoryId = "myorg/myrepo"
            BranchName       = "main"
          }
          output_artifacts = ["source_output"]
        }
      ]
    },
    {
      name = "Build"
      actions = [
        {
          name          = "Build"
          category      = "Build"
          owner         = "AWS"
          provider      = "CodeBuild"
          version       = "1"
          configuration = {
            ProjectName = "myapp-production"
          }
          input_artifacts  = ["source_output"]
          output_artifacts = ["build_output"]
        }
      ]
    }
  ]
}
```

### With Existing Artifact Bucket

```hcl
module "codepipeline" {
  source = "../../modules/regional/cicd/codepipeline"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  create_artifact_bucket = false
  artifact_bucket_name   = "my-existing-artifacts-bucket"
  kms_key_arn            = module.kms.arn

  stages = [
    # ... stage definitions
  ]
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|------|---------|----------|------------|
| Enabled | No | Yes | Yes | Yes |
| Artifact Bucket | Yes | Yes | Yes | Yes |
| Pipeline Type | V2 | V2 | V2 | V2 |
| Execution Mode | QUEUED | QUEUED | QUEUED | QUEUED |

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
| enabled | Enable pipeline | `bool` | tier default | no |
| create_artifact_bucket | Create S3 artifact bucket | `bool` | tier default | no |
| artifact_bucket_name | Existing bucket name | `string` | `null` | no |
| source_bucket_arns | Other S3 buckets the pipeline reads | `list(string)` | `[]` | no |
| passable_role_arns | ECS roles the pipeline may pass | `list(string)` | roles of the account, only to ECS tasks | no |
| pipeline_type | Pipeline type (V1/V2) | `string` | tier default | no |
| execution_mode | Execution mode | `string` | tier default | no |
| stages | Pipeline stages | `list(object)` | `[]` | no |
| kms_key_arn | KMS key ARN | `string` | `null` | no |
| connection_arn | CodeStar connection ARN | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Pipeline ID (empty if disabled) |
| arn | Pipeline ARN |
| name | Pipeline name |
| artifact_bucket_name | Artifact bucket name |
| artifact_bucket_arn | Artifact bucket ARN |
| service_role_arn | IAM service role ARN |
| config | Resolved configuration (enabled, pipeline_type, execution_mode, etc.) |
