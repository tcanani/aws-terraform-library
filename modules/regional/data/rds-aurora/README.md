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
- Automatic password generation
- Custom parameter groups

## Usage

### Basic Serverless (Starter)

```hcl
module "aurora" {
  source = "../../modules/regional/data/rds-aurora"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.db_sg.id]
}
```

### Standard with Performance Insights

```hcl
module "aurora" {
  source = "../../modules/regional/data/rds-aurora"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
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
  source = "../../modules/regional/data/rds-aurora"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vpc_id             = module.vpc.id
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
  source = "../../modules/regional/data/rds-aurora"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  engine = "aurora-mysql"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.db_sg.id]
}
```

### With Custom Parameters

```hcl
module "aurora" {
  source = "../../modules/regional/data/rds-aurora"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
| random | >= 3.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| subnet_ids | Subnet IDs | `list(string)` | n/a | yes |
| security_group_ids | Security group IDs | `list(string)` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| engine | aurora-postgresql or aurora-mysql | `string` | `"aurora-postgresql"` | no |
| engine_version | Engine version | `string` | `null` | no |
| engine_mode | serverless or provisioned | `string` | tier default | no |
| serverless_min_capacity | Min ACU | `number` | tier default | no |
| serverless_max_capacity | Max ACU | `number` | tier default | no |
| instance_class | Instance class | `string` | tier default | no |
| instance_count | Number of instances | `number` | tier default | no |
| database_name | Database name | `string` | auto | no |
| master_username | Master username | `string` | `"dbadmin"` | no |
| master_password | Master password | `string` | auto-generated | no |
| multi_az | Enable Multi-AZ | `bool` | tier default | no |
| backup_retention_period | Backup retention days | `number` | tier default | no |
| storage_encrypted | Enable encryption | `bool` | `true` | no |
| kms_key_id | KMS key ID | `string` | `null` | no |
| deletion_protection | Enable deletion protection | `bool` | tier default | no |
| performance_insights_enabled | Enable PI | `bool` | tier default | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Cluster identifier |
| arn | Cluster ARN |
| endpoint | Writer endpoint |
| reader_endpoint | Reader endpoint |
| port | Database port |
| database_name | Database name |
| master_username | Master username |
| master_password | Master password (sensitive) |
| connection_string | Connection string (sensitive) |
| instance_ids | Instance identifiers |
| config | Resolved configuration |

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
