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
  source = "path/to/compositions/ci-cd-stack"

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
  source = "path/to/compositions/ci-cd-stack"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
