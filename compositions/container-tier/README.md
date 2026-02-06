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
  source = "path/to/compositions/container-tier"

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
  source = "path/to/compositions/container-tier"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
