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
  source = "../../modules/regional/data/rds-instance"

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
  source = "../../modules/regional/data/rds-instance"

  name        = "myapp-db"
  environment = "production"
  tier        = "standard"

  subnet_ids         = module.vpc.config.private_subnet_ids
  security_group_ids = [module.sg_db.id]

  database_name          = "myapp"
  engine                 = "postgres"
  engine_version         = "16.4"
  max_allocated_storage  = 200

  parameter_group_family = "postgres16"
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
  source = "../../modules/regional/data/rds-instance"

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
  source = "../../modules/regional/data/rds-instance"

  name        = "myapp-mysql"
  environment = "production"
  tier        = "standard"

  engine         = "mysql"
  engine_version = "8.0"

  subnet_ids         = module.vpc.config.private_subnet_ids
  security_group_ids = [module.sg_db.id]

  database_name          = "myapp"
  parameter_group_family = "mysql8.0"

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
| subnet_ids | Subnet IDs for DB subnet group | `list(string)` | n/a | yes |
| security_group_ids | Security group IDs | `list(string)` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| engine | Database engine | `string` | `"postgres"` | no |
| engine_version | Engine version | `string` | `"16.4"` | no |
| instance_class | Instance class | `string` | tier default | no |
| allocated_storage | Storage in GB | `number` | tier default | no |
| max_allocated_storage | Max storage for autoscaling | `number` | `null` | no |
| storage_type | gp3, io1, io2 | `string` | tier default | no |
| iops | Provisioned IOPS | `number` | tier default | no |
| multi_az | Multi-AZ deployment | `bool` | tier default | no |
| backup_retention_period | Backup retention days | `number` | tier default | no |
| backup_window | Backup window | `string` | `"03:00-04:00"` | no |
| maintenance_window | Maintenance window | `string` | `"Mon:04:00-Mon:05:00"` | no |
| deletion_protection | Deletion protection | `bool` | tier default | no |
| skip_final_snapshot | Skip final snapshot | `bool` | `false` | no |
| final_snapshot_identifier | Final snapshot name | `string` | auto | no |
| database_name | Default database name | `string` | `null` | no |
| master_username | Master username | `string` | `"admin"` | no |
| manage_master_user_password | Manage password via Secrets Manager | `bool` | `true` | no |
| storage_encrypted | Enable encryption | `bool` | `true` | no |
| kms_key_id | KMS key ARN | `string` | `null` | no |
| publicly_accessible | Public access | `bool` | `false` | no |
| performance_insights_enabled | Performance Insights | `bool` | tier default | no |
| monitoring_interval | Monitoring interval (seconds) | `number` | `0` | no |
| monitoring_role_arn | Monitoring IAM role ARN | `string` | `null` | no |
| parameter_group_family | Parameter group family | `string` | `null` | no |
| parameters | DB parameters map | `map(string)` | `{}` | no |
| apply_immediately | Apply changes immediately | `bool` | `false` | no |
| auto_minor_version_upgrade | Auto minor upgrades | `bool` | `true` | no |
| copy_tags_to_snapshot | Copy tags to snapshots | `bool` | `true` | no |
| ca_cert_identifier | CA certificate ID | `string` | `null` | no |
| enabled_cloudwatch_logs_exports | Log exports | `list(string)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | RDS instance ID |
| arn | RDS instance ARN |
| name | RDS instance identifier |
| config | Resolved configuration (endpoint, address, port, database_name, master_username, engine, engine_version) |

## Notes

### Master Password Management

By default, `manage_master_user_password = true` delegates password management to AWS Secrets Manager. The password is automatically rotated and never exposed in Terraform state.

### Storage Autoscaling

Set `max_allocated_storage` to enable storage autoscaling. RDS will automatically increase storage when the free storage threshold is crossed, up to the specified maximum.

### Parameter Groups

To use a custom parameter group, set `parameter_group_family` (e.g., "postgres16") and provide parameters as a map. The module creates a parameter group with `create_before_destroy` lifecycle to avoid downtime during changes.
