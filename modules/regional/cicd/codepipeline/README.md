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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/cicd/codepipeline?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/cicd/codepipeline?ref=main"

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

## Permissions

The role reaches only what the stages name: the CodeBuild projects, CodeDeploy applications, ECS services, Lambda functions and approval topics in the `configuration` of each action. Set `passable_role_arns` to the task and execution roles of your ECS services, or the pipeline may pass any role of the account to ECS.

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
| artifact_bucket_name | Existing S3 bucket name for artifacts (when create_artifact_bucket is false) | `string` | `null` | no |
| connection_arn | CodeStar connection ARN for GitHub/Bitbucket | `string` | `null` | no |
| create_artifact_bucket | Create an S3 artifact bucket (overrides tier default) | `bool` | `null` | no |
| enabled | Enable the pipeline (overrides tier default) | `bool` | `null` | no |
| execution_mode | Pipeline execution mode (overrides tier default) | `string` | `null` | no |
| kms_key_arn | KMS key ARN for artifact encryption | `string` | `null` | no |
| passable_role_arns | ARNs of the ECS task and execution roles that the pipeline may pass when it deploys. When null, any role of the account, only to ECS tasks | `list(string)` | `null` | no |
| pipeline_type | Pipeline type V1 or V2 (overrides tier default) | `string` | `null` | no |
| source_bucket_arns | ARNs of other S3 buckets that the pipeline reads, for S3 source actions | `list(string)` | `[]` | no |
| stages | Pipeline stages configuration | <pre>list(object({<br/>    name = string<br/>    actions = list(object({<br/>      name             = string<br/>      category         = string<br/>      owner            = string<br/>      provider         = string<br/>      version          = string<br/>      configuration    = map(string)<br/>      input_artifacts  = optional(list(string), [])<br/>      output_artifacts = optional(list(string), [])<br/>      run_order        = optional(number, 1)<br/>    }))<br/>  }))</pre> | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | CodePipeline pipeline ARN |
| artifact_bucket_arn | S3 artifact bucket ARN |
| artifact_bucket_name | S3 artifact bucket name |
| config | Resolved configuration for this CodePipeline |
| id | CodePipeline pipeline ID |
| name | CodePipeline pipeline name |
| service_role_arn | CodePipeline IAM service role ARN |
<!-- END_TF_DOCS -->
