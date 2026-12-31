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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ec2-asg?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ec2-asg?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ec2-asg?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ec2-asg?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ec2-asg?ref=main"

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
| security_group_ids | List of security group IDs for instances | `list(string)` | n/a | yes |
| subnet_ids | List of subnet IDs for ASG (typically private subnets) | `list(string)` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| ami_id | AMI ID for instances (uses latest Amazon Linux 2023 if not specified) | `string` | `null` | no |
| cpu_target_value | Target CPU utilization percentage for scaling | `number` | `null` | no |
| create_iam_role | Create IAM role and instance profile | `bool` | `true` | no |
| default_cooldown | Default cooldown period in seconds | `number` | `300` | no |
| desired_capacity | Desired number of instances (defaults to min_size) | `number` | `null` | no |
| enable_cpu_scaling | Enable CPU-based target tracking scaling policy (overrides tier default) | `bool` | `null` | no |
| enable_detailed_monitoring | Enable detailed monitoring (overrides tier default) | `bool` | `null` | no |
| enable_spot | Enable spot instances (overrides tier default) | `bool` | `null` | no |
| enabled_metrics | List of ASG metrics to enable | `list(string)` | <pre>[<br/>  "GroupMinSize",<br/>  "GroupMaxSize",<br/>  "GroupDesiredCapacity",<br/>  "GroupInServiceInstances",<br/>  "GroupPendingInstances",<br/>  "GroupStandbyInstances",<br/>  "GroupTerminatingInstances",<br/>  "GroupTotalInstances"<br/>]</pre> | no |
| health_check_grace_period | Health check grace period in seconds | `number` | `300` | no |
| health_check_type | Health check type: EC2 or ELB | `string` | `"ELB"` | no |
| iam_instance_profile_arn | IAM instance profile ARN (created automatically if not provided) | `string` | `null` | no |
| iam_role_policies | List of IAM policy ARNs to attach to the instance role | `list(string)` | `[]` | no |
| instance_refresh_enabled | Enable instance refresh for rolling updates | `bool` | `true` | no |
| instance_refresh_min_healthy | Minimum healthy percentage during instance refresh | `number` | `50` | no |
| instance_refresh_warmup | Instance warmup time in seconds during refresh | `number` | `300` | no |
| instance_tags | Additional tags for instances (propagated by ASG) | `map(string)` | `{}` | no |
| instance_types | List of instance types (overrides tier default) | `list(string)` | `null` | no |
| key_name | SSH key pair name | `string` | `null` | no |
| max_size | Maximum number of instances (overrides tier default) | `number` | `null` | no |
| min_size | Minimum number of instances (overrides tier default) | `number` | `null` | no |
| on_demand_base_capacity | Minimum on-demand instances (overrides tier default) | `number` | `null` | no |
| on_demand_percentage | Percentage of on-demand instances above base capacity | `number` | `0` | no |
| root_volume_encrypted | Encrypt root volume | `bool` | `true` | no |
| root_volume_kms_key_id | KMS key ID for root volume encryption | `string` | `null` | no |
| root_volume_size | Root volume size in GB (overrides tier default) | `number` | `null` | no |
| root_volume_type | Root volume type (overrides tier default) | `string` | `null` | no |
| scale_out_cooldown | Scale out cooldown in seconds | `number` | `null` | no |
| spot_allocation_strategy | Spot allocation strategy | `string` | `"capacity-optimized"` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| target_group_arns | List of target group ARNs to attach | `list(string)` | `[]` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| user_data | User data script (base64 encoded automatically) | `string` | `null` | no |
| user_data_base64 | User data script (already base64 encoded) | `string` | `null` | no |
| wait_for_capacity_timeout | Timeout for waiting for capacity | `string` | `"10m"` | no |

## Outputs

| Name | Description |
|------|-------------|
| ami_id | AMI ID used by instances |
| arn | Auto Scaling Group ARN |
| asg_name | ASG name (alias for name, for clarity in alarm configs) |
| config | Resolved configuration for this ASG |
| desired_capacity | Desired capacity of the ASG |
| iam_instance_profile_arn | IAM instance profile ARN |
| iam_role_arn | IAM role ARN (if created) |
| iam_role_name | IAM role name (if created) |
| id | Auto Scaling Group ID |
| launch_template_arn | Launch Template ARN |
| launch_template_id | Launch Template ID |
| launch_template_latest_version | Launch Template latest version |
| max_size | Maximum size of the ASG |
| min_size | Minimum size of the ASG |
| name | Auto Scaling Group name |
<!-- END_TF_DOCS -->
