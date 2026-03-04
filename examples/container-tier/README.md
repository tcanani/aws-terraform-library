# Container Tier

Deploys an ECS Fargate service with an ECR repository and VPC endpoints for running containers in private subnets.

## What's Included

- ECS Fargate cluster and service
- ECR repository for container images
- VPC endpoints for Fargate connectivity in private subnets
- CloudWatch log group for container logs
- Configurable autoscaling and environment variables

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- An existing VPC with private subnets and security groups

## Usage

```bash
terraform init
terraform plan -var="vpc_id=vpc-xxx" \
               -var='subnet_ids=["subnet-aaa","subnet-bbb"]' \
               -var='security_group_ids=["sg-xxx"]'
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$50-150/month (ECS Fargate tasks based on CPU/memory, VPC endpoints ~$22/month)
