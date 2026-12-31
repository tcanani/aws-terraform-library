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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/network-stack?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"
}

module "web" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/web-tier?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/acm?ref=main"

  name        = "myapp"
  environment = "production"

  domain_name = "app.example.com"
  zone_id     = data.aws_route53_zone.main.zone_id
}

module "web" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/web-tier?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/web-tier?ref=main"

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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| alb_security_group_id | Security group ID for ALB | `string` | n/a | yes |
| app_security_group_id | Security group ID for application instances | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| private_subnet_ids | Private subnet IDs for EC2 instances | `list(string)` | n/a | yes |
| public_subnet_ids | Public subnet IDs for ALB | `list(string)` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| access_logs_bucket | S3 bucket for ALB access logs | `string` | `null` | no |
| ami_id | AMI ID for EC2 instances (if null, uses latest Amazon Linux 2023) | `string` | `null` | no |
| certificate_arn | ACM certificate ARN for HTTPS | `string` | `null` | no |
| cpu_target_value | Target CPU utilization for scaling | `number` | `70` | no |
| deregistration_delay | Deregistration delay in seconds | `number` | `30` | no |
| desired_capacity | Desired ASG capacity (overrides tier default) | `number` | `null` | no |
| ec2_subnet_id | Subnet ID for standalone EC2 (defaults to first public subnet). Only used when use_asg=false | `string` | `null` | no |
| enable_cpu_scaling | Enable CPU-based auto scaling | `bool` | `true` | no |
| enable_deletion_protection | Enable ALB deletion protection | `bool` | `null` | no |
| enable_spot_instances | Enable spot instances in ASG | `bool` | `false` | no |
| health_check_matcher | Health check response codes | `string` | `"200"` | no |
| health_check_path | Health check path | `string` | `"/health"` | no |
| iam_instance_profile | IAM instance profile name | `string` | `null` | no |
| idle_timeout | ALB idle timeout in seconds | `number` | `60` | no |
| instance_type | EC2 instance type (overrides tier default) | `string` | `null` | no |
| key_name | EC2 key pair name | `string` | `null` | no |
| max_size | Maximum ASG size (overrides tier default) | `number` | `null` | no |
| min_size | Minimum ASG size (overrides tier default) | `number` | `null` | no |
| on_demand_percentage | Percentage of on-demand instances | `number` | `100` | no |
| root_volume_size | Root volume size in GB | `number` | `30` | no |
| scale_out_cooldown | Scale out cooldown in seconds | `number` | `60` | no |
| spot_instance_types | Additional instance types for spot | `list(string)` | `[]` | no |
| stickiness_duration | Stickiness duration in seconds | `number` | `86400` | no |
| stickiness_enabled | Enable session stickiness | `bool` | `false` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| target_port | Target port for application | `number` | `80` | no |
| target_protocol | Target protocol (HTTP or HTTPS) | `string` | `"HTTP"` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |
| use_asg | Use Auto Scaling Group (true) or standalone EC2 (false). If null, resolved by tier (basic=false, others=true) | `bool` | `null` | no |
| user_data | User data script for EC2 instances | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| alb_arn | ALB ARN |
| alb_arn_suffix | ALB ARN suffix (for CloudWatch) |
| alb_dns_name | ALB DNS name |
| alb_id | ALB ID |
| alb_zone_id | ALB Route 53 zone ID |
| asg_arn | Auto Scaling Group ARN |
| asg_id | Auto Scaling Group ID |
| asg_name | Auto Scaling Group name |
| config | Resolved configuration for this web tier |
| ec2_instance_id | EC2 instance ID (when using standalone mode) |
| ec2_private_ip | EC2 private IP (when using standalone mode) |
| ec2_public_ip | EC2 public IP / EIP (when using standalone mode) |
| http_url | HTTP URL |
| https_url | HTTPS URL (if certificate configured) |
| launch_template_id | Launch template ID |
| target_group_arn | Target group ARN |
| target_group_arn_suffix | Target group ARN suffix (for CloudWatch) |
| target_group_id | Target group ID |
<!-- END_TF_DOCS -->
