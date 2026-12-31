# EC2 Instance Module

Standalone EC2 instance with optional Elastic IP. Designed for the **basic** tier
where a single server in a public subnet replaces the ASG pattern.

## Usage

```hcl
module "instance" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ec2-instance?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "basic"

  subnet_id          = module.vpc.public_subnet_ids[0]
  security_group_ids = [module.app_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
  EOF
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Instance Type | t3.micro | t3.small | t3.medium | m5.large |
| Root Volume | 30GB gp3 | 30GB gp3 | 50GB gp3 | 100GB gp3 |
| Elastic IP | Yes | No | No | No |
| Monitoring | Basic | Basic | Detailed | Detailed |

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
| security_group_ids | List of security group IDs for the instance | `list(string)` | n/a | yes |
| subnet_id | Subnet ID for the instance | `string` | n/a | yes |
| ami_id | AMI ID (uses latest Amazon Linux 2023 if not specified) | `string` | `null` | no |
| associate_eip | Associate an Elastic IP (overrides tier default) | `bool` | `null` | no |
| create_iam_role | Create IAM role and instance profile | `bool` | `true` | no |
| enable_detailed_monitoring | Enable detailed monitoring (overrides tier default) | `bool` | `null` | no |
| iam_instance_profile_arn | IAM instance profile ARN (created automatically if not provided) | `string` | `null` | no |
| iam_role_policies | List of IAM policy ARNs to attach to the instance role | `list(string)` | `[]` | no |
| instance_type | EC2 instance type (overrides tier default) | `string` | `null` | no |
| key_name | SSH key pair name | `string` | `null` | no |
| root_volume_encrypted | Encrypt root volume | `bool` | `true` | no |
| root_volume_kms_key_id | KMS key ID for root volume encryption | `string` | `null` | no |
| root_volume_size | Root volume size in GB (overrides tier default) | `number` | `null` | no |
| root_volume_type | Root volume type (overrides tier default) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |
| user_data | User data script (base64 encoded automatically) | `string` | `null` | no |
| user_data_base64 | User data script (already base64 encoded) | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| ami_id | AMI ID used by the instance |
| arn | EC2 instance ARN |
| config | Resolved configuration for this instance |
| eip_id | Elastic IP allocation ID (if created) |
| eip_public_ip | Elastic IP public address (if created) |
| iam_instance_profile_arn | IAM instance profile ARN |
| iam_role_arn | IAM role ARN (if created) |
| iam_role_name | IAM role name (if created) |
| id | EC2 instance ID |
| name | EC2 instance name |
| private_ip | Private IP address |
| public_ip | Public IP (EIP if associated, otherwise instance public IP) |
<!-- END_TF_DOCS -->
