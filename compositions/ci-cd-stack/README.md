# CI/CD Stack Composition

Terraform composition that combines CodeBuild, CodePipeline, and CodeDeploy into a complete CI/CD pipeline on AWS.

## What's Included

- **CodeBuild** project for building and testing code
- **CodePipeline** for orchestrating the delivery pipeline (starter+ tiers)
- **CodeDeploy** for automated deployments with rollback (standard+ tiers)

## Usage

### Starter Tier

```hcl
module "cicd" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/ci-cd-stack?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"  # CodeBuild + CodePipeline, no CodeDeploy

  source_type = "CODEPIPELINE"
  buildspec   = "buildspec.yml"

  stages = [
    {
      name = "Source"
      actions = [{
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
      }]
    },
    {
      name = "Build"
      actions = [{
        name          = "Build"
        category      = "Build"
        owner         = "AWS"
        provider      = "CodeBuild"
        version       = "1"
        configuration = { ProjectName = "myapp-dev" }
        input_artifacts  = ["source_output"]
        output_artifacts = ["build_output"]
      }]
    },
  ]
}
```

### Standard Tier

```hcl
module "cicd" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/ci-cd-stack?ref=main"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"  # CodeBuild + CodePipeline + CodeDeploy

  source_type = "CODEPIPELINE"
  buildspec   = "buildspec.yml"

  compute_platform   = "Server"
  autoscaling_groups = ["myapp-staging-asg"]

  stages = [
    # ... pipeline stages
  ]
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|------|---------|----------|------------|
| Enabled | No | Yes | Yes | Yes |
| CodePipeline | No | Yes | Yes | Yes |
| CodeDeploy | No | No | Yes | Yes |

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
| autoscaling_groups | Auto Scaling group names for deployment | `list(string)` | `[]` | no |
| build_bucket_arns | ARNs of other S3 buckets that the builds may read and write. The artifact bucket of the pipeline is always included | `list(string)` | `[]` | no |
| build_image | Docker image for the build environment | `string` | `"aws/codebuild/amazonlinux-x86_64-standard:6.0"` | no |
| buildspec | Buildspec content or file path | `string` | `null` | no |
| compute_platform | Compute platform (Server, Lambda, or ECS) | `string` | `"Server"` | no |
| connection_arn | CodeStar connection ARN for GitHub/Bitbucket | `string` | `null` | no |
| create_deploy | Whether to create a CodeDeploy application (overrides tier default) | `bool` | `null` | no |
| create_pipeline | Whether to create a CodePipeline (overrides tier default) | `bool` | `null` | no |
| ec2_tag_filters | EC2 tag filters for deployment target | <pre>list(object({<br/>    key   = string<br/>    type  = string<br/>    value = string<br/>  }))</pre> | `[]` | no |
| ecs_service | ECS service deployment target | <pre>object({<br/>    cluster_name = string<br/>    service_name = string<br/>  })</pre> | `null` | no |
| enabled | Whether to create any resources (overrides tier default) | `bool` | `null` | no |
| environment_variables | Build environment variables | <pre>list(object({<br/>    name  = string<br/>    value = string<br/>    type  = string<br/>  }))</pre> | `[]` | no |
| kms_key_arn | Shared KMS key ARN for encryption | `string` | `null` | no |
| source_location | Source repository location/URL | `string` | `null` | no |
| source_type | Source type (CODEPIPELINE, CODECOMMIT, GITHUB, S3, etc.) | `string` | `"CODEPIPELINE"` | no |
| stages | Pipeline stages configuration | <pre>list(object({<br/>    name = string<br/>    actions = list(object({<br/>      name             = string<br/>      category         = string<br/>      owner            = string<br/>      provider         = string<br/>      version          = string<br/>      configuration    = map(string)<br/>      input_artifacts  = optional(list(string), [])<br/>      output_artifacts = optional(list(string), [])<br/>      run_order        = optional(number, 1)<br/>    }))<br/>  }))</pre> | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| target_group_pair | Blue/green deployment target group pair configuration | <pre>object({<br/>    prod_target_group = string<br/>    test_target_group = string<br/>    prod_listener_arn = string<br/>    test_listener_arn = optional(string)<br/>  })</pre> | `null` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |
| trigger_sns_topic_arn | SNS topic ARN for deployment notifications | `string` | `null` | no |
| vpc_config | VPC configuration for private builds | <pre>object({<br/>    vpc_id             = string<br/>    subnets            = list(string)<br/>    security_group_ids = list(string)<br/>  })</pre> | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| artifact_bucket_name | S3 artifact bucket name |
| codebuild_project_arn | CodeBuild project ARN |
| codebuild_project_name | CodeBuild project name |
| codebuild_role_arn | CodeBuild IAM service role ARN |
| codedeploy_app_name | CodeDeploy application name |
| codedeploy_group_name | CodeDeploy deployment group name |
| config | Resolved configuration for this CI/CD stack |
| pipeline_arn | CodePipeline pipeline ARN |
| pipeline_name | CodePipeline pipeline name |
<!-- END_TF_DOCS -->
