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
  source = "path/to/compositions/data-tier"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  vpc_id                     = module.network.vpc_id
  data_subnet_ids            = module.network.data_subnet_ids
  database_security_group_id = module.network.database_security_group_id
  cache_security_group_id    = module.network.cache_security_group_id
}
```

### Standard Tier

```hcl
module "data" {
  source = "path/to/compositions/data-tier"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"

  vpc_id                     = module.network.vpc_id
  data_subnet_ids            = module.network.data_subnet_ids
  database_security_group_id = module.network.database_security_group_id
  cache_security_group_id    = module.network.cache_security_group_id

  database_name = "myapp_staging"
}
```

### Enterprise Tier with KMS

```hcl
module "data" {
  source = "path/to/compositions/data-tier"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vpc_id                     = module.network.vpc_id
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
  source = "path/to/compositions/data-tier"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  vpc_id                     = module.network.vpc_id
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
| environment | Environment name | `string` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| data_subnet_ids | Data subnet IDs | `list(string)` | n/a | yes |
| database_security_group_id | Database SG ID | `string` | n/a | yes |
| tier | Preset tier | `string` | `"standard"` | no |
| create_database | Create RDS Aurora | `bool` | `true` | no |
| database_engine | Database engine | `string` | `"aurora-postgresql"` | no |
| database_name | Database name | `string` | `"app"` | no |
| database_master_username | Master username | `string` | `"dbadmin"` | no |
| database_master_password | Master password | `string` | `null` | no |
| database_instance_class | Instance class | `string` | `null` | no |
| database_instance_count | Instance count | `number` | `null` | no |
| database_serverless | Use Serverless v2 | `bool` | `null` | no |
| database_deletion_protection | Deletion protection | `bool` | `null` | no |
| create_cache | Create ElastiCache | `bool` | `true` | no |
| cache_security_group_id | Cache SG ID | `string` | `null` | no |
| cache_node_type | Cache node type | `string` | `null` | no |
| cache_cluster_mode | Cache cluster mode | `bool` | `null` | no |
| create_secrets | Create secrets | `bool` | `true` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| database_id | Database cluster ID |
| database_endpoint | Database writer endpoint |
| database_reader_endpoint | Database reader endpoint |
| database_port | Database port |
| database_name | Database name |
| database_connection_string | Connection string |
| cache_id | Cache replication group ID |
| cache_endpoint | Cache endpoint |
| cache_port | Cache port |
| database_secret_arn | Database secret ARN |
| cache_secret_arn | Cache secret ARN |
| config | Resolved configuration summary |
