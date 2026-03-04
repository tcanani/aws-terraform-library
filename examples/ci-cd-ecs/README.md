# CI/CD Pipeline for ECS

Deploys a CI/CD pipeline using AWS CodePipeline, CodeBuild, and CodeDeploy to build Docker images and deploy them to an ECS service. Supports blue/green deployments for standard+ tiers.

## What's Included

- CodePipeline with Source, Build, and Deploy stages
- CodeBuild project for Docker image builds
- CodeDeploy application for ECS deployments
- CodeStar Connection integration for GitHub/Bitbucket sources

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- An existing ECS cluster and service (e.g., from the `container-tier` example)
- A CodeStar Connection ARN (created via AWS Console for GitHub/Bitbucket)

## Usage

```bash
terraform init
terraform plan -var="connection_arn=arn:aws:codestar-connections:..." \
               -var="source_repo=myorg/myrepo" \
               -var="cluster_name=my-cluster" \
               -var="service_name=my-service"
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$10-30/month (CodePipeline $1/pipeline + CodeBuild per-minute pricing)
