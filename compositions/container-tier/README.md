# Container Tier Composition

Terraform composition that combines ECR, ECS Cluster, ECS Service, and VPC Endpoints into a turnkey container deployment on Fargate.

## What's Included

- **ECR** repository for container images (optional)
- **VPC Endpoints** for Fargate in private subnets (optional)
- **ECS Cluster** with Fargate capacity providers
- **ECS Service** with task definition, autoscaling, and load balancer integration

## Usage

### Starter Tier

```hcl
module "containers" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/container-tier?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"  # 1 task, no autoscaling

  vpc_id             = module.network.vpc_id
  subnet_ids         = module.network.private_subnet_ids
  security_group_ids = [module.network.app_security_group_id]

  container_image = "nginx:latest"
  container_port  = 80
}
```

### Standard Tier

```hcl
module "containers" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/container-tier?ref=main"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"  # 2 tasks, autoscaling enabled

  vpc_id             = module.network.vpc_id
  subnet_ids         = module.network.private_subnet_ids
  security_group_ids = [module.network.app_security_group_id]

  container_image  = "123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest"
  container_port   = 8080
  target_group_arn = module.web.target_group_arn

  environment_variables = {
    NODE_ENV = "staging"
  }
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Desired Count | 1 | 2 | 3 |
| Autoscaling | No | Yes | Yes |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| container_image | Container image URI (e.g., 123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest) | `string` | n/a | yes |
| container_port | Port the container listens on | `number` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| security_group_ids | Security group IDs for ECS tasks | `list(string)` | n/a | yes |
| subnet_ids | Private subnet IDs for ECS tasks | `list(string)` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| create_ecr | Create an ECR repository | `bool` | `true` | no |
| desired_count | Desired number of ECS tasks (overrides tier default) | `number` | `null` | no |
| enable_autoscaling | Enable application autoscaling (overrides tier default) | `bool` | `null` | no |
| enable_vpc_endpoints | Create VPC endpoints for Fargate in private subnets | `bool` | `true` | no |
| endpoint_subnet_ids | Subnet IDs for VPC endpoints (defaults to subnet_ids if not provided) | `list(string)` | `null` | no |
| environment_variables | Environment variables for the container | `map(string)` | `{}` | no |
| secrets | Secrets for the container (map of name to Secrets Manager or SSM Parameter ARN) | `map(string)` | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| target_group_arn | Target group ARN for load balancer integration (optional) | `string` | `null` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_arn | ECS cluster ARN |
| cluster_id | ECS cluster ID |
| cluster_name | ECS cluster name |
| config | Resolved configuration for this container tier |
| ecr_repository_arn | ECR repository ARN |
| ecr_repository_url | ECR repository URL |
| log_group_name | CloudWatch log group name for the service |
| service_id | ECS service ID |
| service_name | ECS service name |
| task_definition_arn | Task definition ARN |
| vpc_endpoint_ids | VPC endpoint IDs |
<!-- END_TF_DOCS -->
