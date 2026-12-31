# RDS Aurora Module

Creates an Aurora PostgreSQL or MySQL cluster with support for Serverless v2 and provisioned modes.

## Features

- Aurora PostgreSQL and MySQL
- Serverless v2 (auto-scaling)
- Provisioned instances
- Multi-AZ deployment
- Performance Insights
- Enhanced Monitoring
- Encryption at rest
- IAM authentication
- Master password managed by RDS in Secrets Manager, out of the Terraform state
- Custom parameter groups

## Usage

### Basic Serverless (Starter)

```hcl
module "aurora" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-aurora?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.db_sg.id]
}
```

### Standard with Performance Insights

```hcl
module "aurora" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-aurora?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.db_sg.id]

  # Custom capacity
  serverless_min_capacity = 1
  serverless_max_capacity = 16
}
```

### Enterprise Provisioned

```hcl
module "aurora" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-aurora?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.db_sg.id]

  # Override instance config
  instance_class = "db.r6g.xlarge"
  instance_count = 3

  # KMS encryption
  kms_key_id = module.kms.key_arn
}
```

### MySQL Instead of PostgreSQL

```hcl
module "aurora_mysql" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-aurora?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  engine = "aurora-mysql"

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.db_sg.id]
}
```

### With Custom Parameters

```hcl
module "aurora" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-aurora?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.db_sg.id]

  cluster_parameters = [
    {
      name  = "log_statement"
      value = "all"
    }
  ]

  instance_parameters = [
    {
      name  = "log_min_duration_statement"
      value = "1000"
    }
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Engine Mode | Serverless v2 | Serverless v2 | Provisioned |
| Min Capacity | 0.5 ACU | 0.5 ACU | N/A |
| Max Capacity | 2 ACU | 8 ACU | N/A |
| Instance Class | N/A | N/A | db.r6g.large |
| Instance Count | 1 | 2 | 2 |
| Multi-AZ | No | Yes | Yes |
| Backup Retention | 7 days | 30 days | 35 days (RDS maximum) |
| Deletion Protection | No | Yes | Yes |
| Performance Insights | No | Yes (7 days) | Yes (31 days) |

## Serverless v2 Capacity

Aurora Serverless v2 scales in ACU (Aurora Capacity Units):
- 1 ACU = ~2 GB RAM
- Min: 0.5 ACU, Max: 128 ACU
- Scales based on load automatically

## Notes

### Connecting

```bash
# PostgreSQL
psql -h <endpoint> -U dbadmin -d <database>

# MySQL
mysql -h <endpoint> -u dbadmin -p <database>
```

### IAM Authentication

IAM authentication is enabled by default. Generate auth tokens:

```bash
aws rds generate-db-auth-token \
  --hostname <endpoint> \
  --port 5432 \
  --username <iam-user>
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
| random | >= 3.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| security_group_ids | List of security group IDs for the cluster | `list(string)` | n/a | yes |
| subnet_ids | List of subnet IDs for the DB subnet group (typically data subnets) | `list(string)` | n/a | yes |
| availability_zones | List of availability zones (auto-selected if not specified) | `list(string)` | `null` | no |
| backup_retention_period | Backup retention period in days (overrides tier default) | `number` | `null` | no |
| cluster_parameters | List of cluster parameter overrides | <pre>list(object({<br/>    name         = string<br/>    value        = string<br/>    apply_method = optional(string, "immediate")<br/>  }))</pre> | `[]` | no |
| copy_tags_to_snapshot | Copy tags to snapshots | `bool` | `true` | no |
| database_name | Name of the default database | `string` | `null` | no |
| deletion_protection | Enable deletion protection (overrides tier default) | `bool` | `null` | no |
| enabled_cloudwatch_logs_exports | List of log types to export to CloudWatch | `list(string)` | `null` | no |
| engine | Database engine: aurora-postgresql or aurora-mysql | `string` | `"aurora-postgresql"` | no |
| engine_mode | Engine mode: provisioned or serverless (overrides tier default) | `string` | `null` | no |
| engine_version | Database engine version (uses latest if not specified) | `string` | `null` | no |
| final_snapshot_identifier | Final snapshot identifier (auto-generated if not provided) | `string` | `null` | no |
| iam_database_authentication_enabled | Enable IAM database authentication | `bool` | `true` | no |
| instance_class | Instance class for provisioned mode (overrides tier default) | `string` | `null` | no |
| instance_count | Number of instances for provisioned mode (overrides tier default) | `number` | `null` | no |
| instance_parameters | List of instance parameter overrides | <pre>list(object({<br/>    name         = string<br/>    value        = string<br/>    apply_method = optional(string, "immediate")<br/>  }))</pre> | `[]` | no |
| kms_key_id | KMS key ID for encryption (uses AWS managed key if not provided) | `string` | `null` | no |
| manage_master_user_password | Let RDS create, store and rotate the master password in Secrets Manager, out of the Terraform state. Ignored when master_password is set | `bool` | `true` | no |
| master_password | Master password. It is kept in the Terraform state. When null, RDS manages it, or one is generated if manage_master_user_password is false | `string` | `null` | no |
| master_user_secret_kms_key_id | KMS key for the secret RDS manages (default: the AWS key of Secrets Manager) | `string` | `null` | no |
| master_username | Master username | `string` | `"dbadmin"` | no |
| monitoring_interval | Enhanced monitoring interval in seconds (0, 1, 5, 10, 15, 30, 60) | `number` | `0` | no |
| multi_az | Enable Multi-AZ deployment (overrides tier default) | `bool` | `null` | no |
| performance_insights_enabled | Enable Performance Insights (overrides tier default) | `bool` | `null` | no |
| performance_insights_kms_key_id | KMS key ID for Performance Insights | `string` | `null` | no |
| performance_insights_retention_period | Performance Insights retention in days (7, 31, 62, 93, 124, 155, 186, 217, 248, 279, 310, 341, 372, 403, 434, 465, 496, 527, 558, 589, 620, 651, 682, 713, 731) | `number` | `null` | no |
| port | Database port | `number` | `null` | no |
| preferred_backup_window | Preferred backup window (e.g., 03:00-04:00) | `string` | `"03:00-04:00"` | no |
| preferred_maintenance_window | Preferred maintenance window (e.g., Mon:04:00-Mon:05:00) | `string` | `"Mon:04:00-Mon:05:00"` | no |
| serverless_max_capacity | Maximum ACU capacity for serverless v2 (0.5-128) | `number` | `null` | no |
| serverless_min_capacity | Minimum ACU capacity for serverless v2 (0.5-128) | `number` | `null` | no |
| skip_final_snapshot | Skip final snapshot on deletion | `bool` | `false` | no |
| storage_encrypted | Enable storage encryption | `bool` | `true` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Cluster ARN |
| cluster_identifier | Cluster identifier |
| cluster_resource_id | Cluster resource ID |
| config | Resolved configuration for this cluster |
| connection_string | PostgreSQL/MySQL connection string (without password) |
| database_name | Database name |
| endpoint | Writer endpoint |
| id | Cluster identifier |
| instance_arns | List of instance ARNs |
| instance_endpoints | List of instance endpoints |
| instance_ids | List of instance identifiers |
| master_password | Master password (null when RDS manages it) |
| master_user_secret_arn | ARN of the secret with the username and password (null unless RDS manages the password) |
| master_username | Master username |
| name | Cluster identifier (alias for id) |
| port | Database port |
| reader_endpoint | Reader endpoint |
| security_group_ids | Security group IDs (passthrough) |
| subnet_group_name | DB subnet group name |
<!-- END_TF_DOCS -->
