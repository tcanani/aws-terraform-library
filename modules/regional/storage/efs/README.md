# EFS Module

Creates an Amazon EFS file system with mount targets, optional access points, backup policy, and a dedicated security group.

## Features

- Configurable performance and throughput modes
- Encryption at rest (AWS managed or KMS CMK)
- Mount targets across multiple subnets
- Dedicated security group for NFS access
- Optional access points with POSIX user and root directory
- Lifecycle policies for Infrequent Access tiering
- AWS Backup integration

## Usage

### Basic (with tier)

```hcl
module "efs" {
  source = "../../modules/regional/storage/efs"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id     = module.vpc.id
  subnet_ids = module.vpc.config.private_subnet_ids

  allowed_security_group_ids = [module.ec2.config.security_group_id]
}
```

### Enterprise with KMS and Access Points

```hcl
module "efs" {
  source = "../../modules/regional/storage/efs"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vpc_id     = module.vpc.id
  subnet_ids = module.vpc.config.private_subnet_ids
  kms_key_id = module.kms.arn

  allowed_security_group_ids = [module.ec2.config.security_group_id]

  access_points = {
    app = {
      posix_user = {
        uid = 1000
        gid = 1000
      }
      root_directory = {
        path = "/app"
        creation_info = {
          owner_uid   = 1000
          owner_gid   = 1000
          permissions = "755"
        }
      }
    }
  }
}
```

### Starter with Minimal Cost

```hcl
module "efs" {
  source = "../../modules/regional/storage/efs"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  vpc_id     = module.vpc.id
  subnet_ids = [module.vpc.config.private_subnet_ids[0]]

  allowed_security_group_ids = [module.ec2.config.security_group_id]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Performance Mode | generalPurpose | generalPurpose | generalPurpose |
| Throughput Mode | bursting | elastic | elastic |
| Backup | No | Yes | Yes |
| Lifecycle to IA | No | No | AFTER_30_DAYS |
| Lifecycle to Primary | No | No | AFTER_1_ACCESS |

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
| tier | Preset tier | `string` | `null` | no |
| vpc_id | VPC ID | `string` | n/a | yes |
| subnet_ids | Subnet IDs for mount targets | `list(string)` | n/a | yes |
| performance_mode | generalPurpose or maxIO | `string` | tier default | no |
| throughput_mode | bursting, provisioned, or elastic | `string` | tier default | no |
| provisioned_throughput_in_mibps | Provisioned throughput | `number` | `null` | no |
| encrypted | Enable encryption at rest | `bool` | `true` | no |
| kms_key_id | KMS key ARN | `string` | `null` | no |
| allowed_security_group_ids | SGs allowed NFS access | `list(string)` | `[]` | no |
| enable_backup | Enable AWS Backup | `bool` | tier default | no |
| lifecycle_policy_transition_to_ia | IA transition policy | `string` | tier default | no |
| lifecycle_policy_transition_to_primary | Primary transition policy | `string` | tier default | no |
| access_points | Map of access points | `map(object)` | `{}` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | EFS file system ID |
| arn | EFS file system ARN |
| name | EFS file system name |
| config | Resolved configuration (dns_name, mount_target_ids, security_group_id, access_point_ids) |
