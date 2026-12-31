# RDS Instance Module

Creates a standalone AWS RDS database instance with configurable engine, storage, high availability, encryption, monitoring, and parameter group.

## Features

- Multiple engine support (PostgreSQL, MySQL, MariaDB, etc.)
- Managed master password via Secrets Manager
- Multi-AZ deployment (Standard/Enterprise)
- Storage autoscaling
- Provisioned IOPS (Enterprise)
- Performance Insights (Standard/Enterprise)
- Enhanced Monitoring support
- Custom parameter groups
- Deletion protection (Enterprise)
- CloudWatch log exports

## Usage

### Basic (with tier)

```hcl
module "rds" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-instance?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  subnet_ids         = module.vpc.config.private_subnet_ids
  security_group_ids = [module.sg_db.id]

  database_name = "myapp"
}
```

### Standard with Custom Parameters

```hcl
module "rds" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-instance?ref=main"

  name        = "myapp-db"
  environment = "production"
  tier        = "standard"

  subnet_ids         = module.vpc.config.private_subnet_ids
  security_group_ids = [module.sg_db.id]

  database_name          = "myapp"
  engine                 = "postgres"
  engine_version         = "17"
  max_allocated_storage  = 200

  parameter_group_family = "postgres17"
  parameters = {
    "log_connections"    = "1"
    "log_disconnections" = "1"
  }

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
}
```

### Enterprise with Encryption

```hcl
module "rds" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-instance?ref=main"

  name        = "myapp-db"
  environment = "production"
  tier        = "enterprise"

  subnet_ids         = module.vpc.config.private_subnet_ids
  security_group_ids = [module.sg_db.id]

  database_name = "myapp"
  kms_key_id    = module.kms.arn

  monitoring_interval = 60
  monitoring_role_arn = aws_iam_role.rds_monitoring.arn

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
}
```

### MySQL Engine

```hcl
module "rds_mysql" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-instance?ref=main"

  name        = "myapp-mysql"
  environment = "production"
  tier        = "standard"

  engine         = "mysql"
  engine_version = "8.4"

  subnet_ids         = module.vpc.config.private_subnet_ids
  security_group_ids = [module.sg_db.id]

  database_name          = "myapp"
  parameter_group_family = "mysql8.4"

  enabled_cloudwatch_logs_exports = ["audit", "error", "general", "slowquery"]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Instance Class | db.t3.micro | db.t3.small | db.r6g.large |
| Storage | 20 GB gp3 | 50 GB gp3 | 100 GB io1 (3000 IOPS) |
| Multi-AZ | No | Yes | Yes |
| Backup Retention | 7 days | 14 days | 35 days |
| Deletion Protection | No | No | Yes |
| Performance Insights | No | Yes | Yes |

## Notes

### Master Password Management

By default, `manage_master_user_password = true` delegates password management to AWS Secrets Manager. The password is automatically rotated and never exposed in Terraform state.

### Storage Autoscaling

Set `max_allocated_storage` to enable storage autoscaling. RDS will automatically increase storage when the free storage threshold is crossed, up to the specified maximum.

### Parameter Groups

To use a custom parameter group, set `parameter_group_family` (e.g., "postgres17") and provide parameters as a map. The module creates a parameter group with `create_before_destroy` lifecycle to avoid downtime during changes.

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
| security_group_ids | List of security group IDs for the RDS instance | `list(string)` | n/a | yes |
| subnet_ids | List of subnet IDs for the DB subnet group | `list(string)` | n/a | yes |
| allocated_storage | Allocated storage in GB (overrides tier default) | `number` | `null` | no |
| apply_immediately | Apply changes immediately instead of during maintenance window | `bool` | `false` | no |
| auto_minor_version_upgrade | Enable automatic minor version upgrades | `bool` | `true` | no |
| backup_retention_period | Backup retention period in days (overrides tier default) | `number` | `null` | no |
| backup_window | Preferred backup window (e.g., 03:00-04:00) | `string` | `"03:00-04:00"` | no |
| ca_cert_identifier | CA certificate identifier for the DB instance | `string` | `null` | no |
| copy_tags_to_snapshot | Copy tags to snapshots | `bool` | `true` | no |
| database_name | Name of the default database to create | `string` | `null` | no |
| deletion_protection | Enable deletion protection (overrides tier default) | `bool` | `null` | no |
| enabled_cloudwatch_logs_exports | List of log types to export to CloudWatch | `list(string)` | `[]` | no |
| engine | Database engine (e.g., postgres, mysql, mariadb) | `string` | `"postgres"` | no |
| engine_version | Database engine version. With only the major version, RDS picks the minor one | `string` | `"17"` | no |
| final_snapshot_identifier | Name of the final snapshot (auto-generated if not provided) | `string` | `null` | no |
| instance_class | RDS instance class (overrides tier default) | `string` | `null` | no |
| iops | Provisioned IOPS (for io1/io2 storage types, overrides tier default) | `number` | `null` | no |
| kms_key_id | KMS key ARN for storage encryption | `string` | `null` | no |
| maintenance_window | Preferred maintenance window (e.g., Mon:04:00-Mon:05:00) | `string` | `"Mon:04:00-Mon:05:00"` | no |
| manage_master_user_password | Let RDS manage the master user password via Secrets Manager | `bool` | `true` | no |
| master_username | Master username for the database | `string` | `"dbadmin"` | no |
| max_allocated_storage | Maximum storage for autoscaling in GB (null disables autoscaling) | `number` | `null` | no |
| monitoring_interval | Enhanced monitoring interval in seconds (0 to disable) | `number` | `0` | no |
| monitoring_role_arn | ARN of the IAM role for enhanced monitoring | `string` | `null` | no |
| multi_az | Enable Multi-AZ deployment (overrides tier default) | `bool` | `null` | no |
| parameter_group_family | Parameter group family (e.g., postgres17). Creates parameter group if set. | `string` | `null` | no |
| parameters | Map of DB parameter name to value | `map(string)` | `{}` | no |
| performance_insights_enabled | Enable Performance Insights (overrides tier default) | `bool` | `null` | no |
| publicly_accessible | Whether the instance is publicly accessible | `bool` | `false` | no |
| skip_final_snapshot | Skip final snapshot when destroying | `bool` | `false` | no |
| storage_encrypted | Enable storage encryption | `bool` | `true` | no |
| storage_type | Storage type: gp3, io1, io2 (overrides tier default) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | RDS instance ARN |
| config | Resolved configuration for this RDS instance |
| id | RDS instance ID |
| master_user_secret_arn | Secret ARN for RDS-managed master user password (null if manage_master_user_password is false) |
| name | RDS instance identifier |
<!-- END_TF_DOCS -->
