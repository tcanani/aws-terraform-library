# Web Tier Composition

Terraform composition that combines ALB, Target Group, and EC2 Auto Scaling Group into a complete web application layer.

## What's Included

- **Application Load Balancer** with HTTPS support and HTTP-to-HTTPS redirect
- **Target Group** with health checks and optional session stickiness
- **EC2 Auto Scaling Group** with launch template and CPU-based scaling
- **Scaling Policies** for automatic capacity adjustment

## Usage

### Basic (with Network Stack)

```hcl
module "network" {
  source = "path/to/compositions/network-stack"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"
}

module "web" {
  source = "path/to/compositions/web-tier"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids

  alb_security_group_id = module.network.alb_security_group_id
  app_security_group_id = module.network.app_security_group_id
}
```

### With HTTPS

```hcl
module "certificate" {
  source = "path/to/modules/regional/security/acm"

  name        = "myapp"
  environment = "production"

  domain_name = "app.example.com"
  zone_id     = data.aws_route53_zone.main.zone_id
}

module "web" {
  source = "path/to/compositions/web-tier"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids

  alb_security_group_id = module.network.alb_security_group_id
  app_security_group_id = module.network.app_security_group_id

  certificate_arn = module.certificate.arn
}
```

### Enterprise with Spot Instances

```hcl
module "web" {
  source = "path/to/compositions/web-tier"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids

  alb_security_group_id = module.network.alb_security_group_id
  app_security_group_id = module.network.app_security_group_id

  certificate_arn = module.certificate.arn

  # Spot instances for cost savings
  enable_spot_instances = true
  spot_instance_types   = ["t3.medium", "t3a.medium", "t2.medium"]
  on_demand_percentage  = 30  # 30% on-demand, 70% spot

  # Custom scaling
  cpu_target_value = 60
  max_size         = 20

  # Custom user data
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y nginx
    systemctl start nginx
    systemctl enable nginx
  EOF
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Instance Type | t3.micro | t3.small | t3.medium |
| Min Size | 1 | 2 | 3 |
| Max Size | 2 | 6 | 10 |
| Desired Capacity | 1 | 2 | 3 |
| Deletion Protection | No | No | Yes |

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Internet                              │
│                            │                                 │
│                    ┌───────┴───────┐                        │
│                    │      ALB      │  ← Public Subnets       │
│                    │   (HTTPS)     │                        │
│                    └───────┬───────┘                        │
│                            │                                 │
│               ┌────────────┼────────────┐                   │
│               │            │            │                    │
│          ┌────┴────┐  ┌────┴────┐  ┌────┴────┐             │
│          │   EC2   │  │   EC2   │  │   EC2   │ ← Private    │
│          │  AZ-1a  │  │  AZ-1b  │  │  AZ-1c  │   Subnets    │
│          └─────────┘  └─────────┘  └─────────┘             │
│                                                              │
│          ← Auto Scaling Group (Target Tracking) →           │
└─────────────────────────────────────────────────────────────┘
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment name | `string` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| public_subnet_ids | Public subnet IDs | `list(string)` | n/a | yes |
| private_subnet_ids | Private subnet IDs | `list(string)` | n/a | yes |
| alb_security_group_id | ALB security group ID | `string` | n/a | yes |
| app_security_group_id | App security group ID | `string` | n/a | yes |
| tier | Preset tier | `string` | `"standard"` | no |
| certificate_arn | ACM certificate ARN | `string` | `null` | no |
| instance_type | EC2 instance type | `string` | `null` | no |
| min_size | Minimum ASG size | `number` | `null` | no |
| max_size | Maximum ASG size | `number` | `null` | no |
| desired_capacity | Desired ASG capacity | `number` | `null` | no |
| health_check_path | Health check path | `string` | `"/health"` | no |
| user_data | User data script | `string` | `null` | no |
| enable_spot_instances | Enable spot instances | `bool` | `false` | no |
| enable_cpu_scaling | Enable CPU scaling | `bool` | `true` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| alb_id | ALB ID |
| alb_arn | ALB ARN |
| alb_dns_name | ALB DNS name |
| alb_zone_id | ALB Route 53 zone ID |
| alb_arn_suffix | ALB ARN suffix |
| target_group_arn | Target group ARN |
| target_group_arn_suffix | Target group ARN suffix |
| asg_id | Auto Scaling Group ID |
| asg_name | Auto Scaling Group name |
| http_url | HTTP URL |
| https_url | HTTPS URL |
| config | Resolved configuration summary |
