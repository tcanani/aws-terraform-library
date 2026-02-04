# EC2 ASG Module

Creates an Auto Scaling Group with Launch Template, IAM role, and optional spot instances.

## Features

- Launch Template with IMDSv2 enforced
- Auto Scaling Group with health checks
- Mixed instances policy (multiple types + spot)
- Instance refresh for rolling updates
- IAM role with SSM and CloudWatch policies
- Target group integration
- Tier-based instance types and scaling

## Usage

### Basic (with tier)

```hcl
module "asg" {
  source = "../../modules/regional/compute/ec2-asg"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.app_sg.id]

  target_group_arns = [module.app_tg.arn]

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    # Install application
  EOF
}
```

### With Custom AMI

```hcl
module "asg" {
  source = "../../modules/regional/compute/ec2-asg"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.app_sg.id]

  ami_id   = "ami-0123456789abcdef0"
  key_name = "my-keypair"

  target_group_arns = [module.app_tg.arn]
}
```

### Enterprise with Spot

```hcl
module "asg" {
  source = "../../modules/regional/compute/ec2-asg"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"  # Enables spot by default

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.app_sg.id]

  # Override spot config
  on_demand_base_capacity = 3     # Always keep 3 on-demand
  on_demand_percentage    = 25    # 25% of additional capacity is on-demand

  target_group_arns = [module.app_tg.arn]
}
```

### Custom Scaling

```hcl
module "asg" {
  source = "../../modules/regional/compute/ec2-asg"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.app_sg.id]

  # Override tier defaults
  min_size         = 4
  max_size         = 20
  desired_capacity = 6

  instance_types = ["c5.xlarge", "c5.2xlarge", "m5.xlarge"]

  target_group_arns = [module.app_tg.arn]
}
```

### With Existing IAM Role

```hcl
module "asg" {
  source = "../../modules/regional/compute/ec2-asg"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.app_sg.id]

  create_iam_role          = false
  iam_instance_profile_arn = aws_iam_instance_profile.existing.arn

  target_group_arns = [module.app_tg.arn]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Instance Types | t3.small, t3.medium | t3.medium, t3.large | m5.large, m5.xlarge, c5.large |
| Min Size | 1 | 2 | 3 |
| Max Size | 2 | 6 | 10 |
| Spot Enabled | No | No | Yes |
| On-Demand Base | 1 | 2 | 2 |
| Detailed Monitoring | No | Yes | Yes |
| Root Volume | 20 GB gp3 | 30 GB gp3 | 50 GB gp3 |

## Security Features

- **IMDSv2 Required**: Instance metadata service v2 enforced
- **Encrypted Volumes**: Root volume encrypted by default
- **SSM Access**: No SSH needed, use Session Manager
- **Least Privilege**: Minimal IAM permissions

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| subnet_ids | Subnet IDs | `list(string)` | n/a | yes |
| security_group_ids | Security group IDs | `list(string)` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| ami_id | AMI ID (latest AL2023 if null) | `string` | `null` | no |
| instance_types | Instance types | `list(string)` | tier default | no |
| min_size | Minimum instances | `number` | tier default | no |
| max_size | Maximum instances | `number` | tier default | no |
| desired_capacity | Desired instances | `number` | min_size | no |
| enable_spot | Enable spot instances | `bool` | tier default | no |
| on_demand_base_capacity | Min on-demand instances | `number` | tier default | no |
| target_group_arns | Target group ARNs | `list(string)` | `[]` | no |
| key_name | SSH key pair | `string` | `null` | no |
| user_data | User data script | `string` | `null` | no |
| root_volume_size | Root volume GB | `number` | tier default | no |
| health_check_type | EC2 or ELB | `string` | `"ELB"` | no |
| create_iam_role | Create IAM role | `bool` | `true` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | ASG ID |
| arn | ASG ARN |
| name | ASG name |
| launch_template_id | Launch Template ID |
| iam_role_arn | IAM role ARN |
| ami_id | AMI ID used |
| config | Resolved configuration |

## Notes

### Scaling Policies

This module creates the ASG but NOT scaling policies. Create them separately:

```hcl
resource "aws_autoscaling_policy" "scale_up" {
  name                   = "${module.asg.name}-scale-up"
  autoscaling_group_name = module.asg.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = 2
  cooldown               = 300
}
```

### Instance Refresh

Instance refresh is enabled by default. When you update the Launch Template,
instances are replaced gradually maintaining 50% healthy capacity.

### SSM Session Manager

Instances have SSM agent and permissions by default. Connect via:

```bash
aws ssm start-session --target i-1234567890abcdef0
```
