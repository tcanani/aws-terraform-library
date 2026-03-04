# ECS Fargate with ALB

Deploys an ECS Fargate service behind an Application Load Balancer with HTTPS support. Wires together individual modules (ECS cluster, ALB, target group, ECS service) for a production-ready container deployment.

## What's Included

- ECS Fargate cluster and service
- Application Load Balancer with HTTP and optional HTTPS listeners
- Target group with health checks (IP target type for Fargate)
- Automatic HTTP-to-HTTPS redirect when a certificate is provided

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- An existing VPC with public and private subnets
- Security groups for ALB and ECS tasks
- ACM certificate ARN (optional, for HTTPS)

## Usage

```bash
terraform init
terraform plan -var="vpc_id=vpc-xxx" \
               -var='public_subnet_ids=["subnet-aaa","subnet-bbb"]' \
               -var='private_subnet_ids=["subnet-ccc","subnet-ddd"]' \
               -var='alb_security_group_ids=["sg-alb"]' \
               -var='ecs_security_group_ids=["sg-ecs"]'
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$80-200/month (ALB ~$25/month + ECS Fargate tasks based on CPU/memory)
