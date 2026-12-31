# Data Tier Composition

Terraform composition that combines RDS Aurora, ElastiCache Redis, and Secrets Manager into a complete data layer.

## What's Included

- **RDS Aurora** (PostgreSQL or MySQL) with Serverless v2 or provisioned instances
- **ElastiCache Redis** with replication or cluster mode
- **Secrets Manager** secrets for database and cache credentials

## Usage

### Starter Tier

```hcl
module "data" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/data-tier?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  data_subnet_ids            = module.network.data_subnet_ids
  database_security_group_id = module.network.database_security_group_id
  cache_security_group_id    = module.network.cache_security_group_id
}
```

### Standard Tier

```hcl
module "data" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/data-tier?ref=main"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"

  data_subnet_ids            = module.network.data_subnet_ids
  database_security_group_id = module.network.database_security_group_id
  cache_security_group_id    = module.network.cache_security_group_id

  database_name = "myapp_staging"
}
```

### Enterprise Tier with KMS

```hcl
module "data" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/data-tier?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  data_subnet_ids            = module.network.data_subnet_ids
  database_security_group_id = module.network.database_security_group_id
  cache_security_group_id    = module.network.cache_security_group_id

  database_name     = "myapp_prod"
  database_kms_key_id = module.kms.key_arn
  cache_kms_key_id    = module.kms.key_arn
  secrets_kms_key_id  = module.kms.key_arn
}
```

### Database Only (No Cache)

```hcl
module "data" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/data-tier?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  data_subnet_ids            = module.network.data_subnet_ids
  database_security_group_id = module.network.database_security_group_id

  create_cache = false
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Database Mode | Serverless v2 | Serverless v2 | Provisioned |
| Database Instances | 1 | 2 | 3 |
| Deletion Protection | No | No | Yes |
| Cache Cluster Mode | No | No | Yes |

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Data Subnets (Private)                     │
│                                                              │
│  ┌───────────────────────────────┐                          │
│  │       RDS Aurora Cluster       │                          │
│  │  ┌──────────┐  ┌──────────┐  │                          │
│  │  │  Writer  │  │  Reader  │  │                          │
│  │  └──────────┘  └──────────┘  │                          │
│  └───────────────────────────────┘                          │
│                                                              │
│  ┌───────────────────────────────┐                          │
│  │      ElastiCache Redis        │                          │
│  │  ┌──────────┐  ┌──────────┐  │                          │
│  │  │ Primary  │  │ Replica  │  │                          │
│  │  └──────────┘  └──────────┘  │                          │
│  └───────────────────────────────┘                          │
│                                                              │
│  ┌───────────────────────────────┐                          │
│  │     Secrets Manager           │                          │
│  │  • database-credentials       │                          │
│  │  • cache-credentials          │                          │
│  └───────────────────────────────┘                          │
└─────────────────────────────────────────────────────────────┘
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
| data_subnet_ids | Data subnet IDs for database and cache | `list(string)` | n/a | yes |
| database_security_group_id | Security group ID for database | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| cache_cluster_mode | Enable cache cluster mode (overrides tier default) | `bool` | `null` | no |
| cache_kms_key_id | KMS key ID for cache encryption | `string` | `null` | no |
| cache_node_type | Cache node type (overrides tier default) | `string` | `null` | no |
| cache_security_group_id | Security group ID for cache | `string` | `null` | no |
| create_cache | Create ElastiCache Redis | `bool` | `true` | no |
| create_database | Create RDS Aurora database | `bool` | `true` | no |
| create_secrets | Create Secrets Manager secrets for credentials | `bool` | `true` | no |
| database_deletion_protection | Enable database deletion protection | `bool` | `null` | no |
| database_engine | Database engine: aurora-postgresql or aurora-mysql | `string` | `"aurora-postgresql"` | no |
| database_instance_class | Database instance class (overrides tier default) | `string` | `null` | no |
| database_instance_count | Number of database instances (overrides tier default) | `number` | `null` | no |
| database_kms_key_id | KMS key ID for database encryption | `string` | `null` | no |
| database_master_password | Database master password. It is kept in the Terraform state. When null, RDS manages it in Secrets Manager | `string` | `null` | no |
| database_master_username | Database master username | `string` | `"dbadmin"` | no |
| database_name | Database name | `string` | `"app"` | no |
| database_serverless | Use Aurora Serverless v2 (overrides tier default) | `bool` | `null` | no |
| secrets_kms_key_id | KMS key ID for secrets encryption | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |

## Outputs

| Name | Description |
|------|-------------|
| cache_arn | Cache replication group ARN |
| cache_auth_token | Cache auth token |
| cache_endpoint | Cache primary endpoint |
| cache_id | Cache replication group ID |
| cache_port | Cache port |
| cache_secret_arn | Cache credentials secret ARN |
| cache_secret_name | Cache credentials secret name |
| config | Resolved configuration for this data tier |
| database_arn | Database cluster ARN |
| database_connection_string | Database connection string |
| database_endpoint | Database writer endpoint |
| database_id | Database cluster ID |
| database_master_password | Database master password (null when RDS manages it) |
| database_master_user_secret_arn | ARN of the secret with the master username and password (null when database_master_password is set) |
| database_master_username | Database master username |
| database_name | Database name |
| database_port | Database port |
| database_reader_endpoint | Database reader endpoint |
| database_secret_arn | ARN of the secret with the connection details. The password is in database_master_user_secret_arn, unless you set one |
| database_secret_name | Database credentials secret name |
<!-- END_TF_DOCS -->
