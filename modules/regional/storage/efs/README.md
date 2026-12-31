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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/storage/efs?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/storage/efs?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/storage/efs?ref=main"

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
| subnet_ids | List of subnet IDs for mount targets | `list(string)` | n/a | yes |
| vpc_id | VPC ID for mount target security group | `string` | n/a | yes |
| access_points | Map of access points to create | <pre>map(object({<br/>    posix_user = optional(object({<br/>      uid            = number<br/>      gid            = number<br/>      secondary_gids = optional(list(number), [])<br/>    }))<br/>    root_directory = optional(object({<br/>      path = string<br/>      creation_info = optional(object({<br/>        owner_uid   = number<br/>        owner_gid   = number<br/>        permissions = string<br/>      }))<br/>    }))<br/>  }))</pre> | `{}` | no |
| allowed_security_group_ids | List of security group IDs allowed to access EFS | `list(string)` | `[]` | no |
| enable_backup | Enable AWS Backup for EFS (overrides tier default) | `bool` | `null` | no |
| encrypted | Enable encryption at rest | `bool` | `true` | no |
| kms_key_id | KMS key ARN for encryption (uses AWS managed key if not provided) | `string` | `null` | no |
| lifecycle_policy_transition_to_ia | Transition to Infrequent Access storage class (overrides tier default, e.g. AFTER_30_DAYS) | `string` | `null` | no |
| lifecycle_policy_transition_to_primary | Transition back to primary storage class (overrides tier default, e.g. AFTER_1_ACCESS) | `string` | `null` | no |
| performance_mode | EFS performance mode: generalPurpose or maxIO (overrides tier default) | `string` | `null` | no |
| provisioned_throughput_in_mibps | Provisioned throughput in MiB/s (only for provisioned throughput mode) | `number` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| throughput_mode | EFS throughput mode: bursting, provisioned, or elastic (overrides tier default) | `string` | `null` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | EFS file system ARN |
| config | Resolved configuration for this EFS file system |
| id | EFS file system ID |
| name | EFS file system name |
<!-- END_TF_DOCS -->
