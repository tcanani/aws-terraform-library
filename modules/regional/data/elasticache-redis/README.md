# ElastiCache Redis Module

Terraform module for creating Amazon ElastiCache Redis clusters with tier-based configuration, supporting both cluster mode and replication group modes.

## Features

- **Tier-based Configuration**: Preset configurations for starter, standard, and enterprise tiers
- **Cluster Mode**: Support for both cluster mode (sharded) and replication group (non-sharded)
- **High Availability**: Multi-AZ support with automatic failover
- **Security**: Encryption at rest, encryption in transit, and AUTH token support
- **Customizable**: Override any tier default with explicit variable values

## Usage

### Basic (Starter Tier)

```hcl
module "redis" {
  source = "path/to/modules/regional/data/elasticache-redis"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.cache_sg.id]
}
```

### Standard Tier (Multi-AZ with Failover)

```hcl
module "redis" {
  source = "path/to/modules/regional/data/elasticache-redis"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.cache_sg.id]

  # Optional: Custom KMS key
  kms_key_id = module.kms.key_arn
}
```

### Enterprise Tier (Cluster Mode)

```hcl
module "redis" {
  source = "path/to/modules/regional/data/elasticache-redis"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.cache_sg.id]

  # Custom parameters
  parameters = [
    {
      name  = "maxmemory-policy"
      value = "volatile-lru"
    }
  ]
}
```

### Custom Configuration

```hcl
module "redis" {
  source = "path/to/modules/regional/data/elasticache-redis"

  name        = "myapp"
  environment = "production"
  # tier = null (default) for custom configuration

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.cache_sg.id]

  # Custom cluster configuration
  node_type               = "cache.r6g.xlarge"
  cluster_mode_enabled    = true
  num_node_groups         = 3
  replicas_per_node_group = 2
  multi_az_enabled        = true

  # Custom backup settings
  snapshot_retention_limit = 30
  snapshot_window          = "02:00-03:00"
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Node Type | cache.t3.micro | cache.t3.small | cache.r6g.large |
| Num Cache Nodes | 1 | 2 | - |
| Cluster Mode | No | No | Yes |
| Node Groups | - | - | 2 |
| Replicas per Group | - | 1 | 1 |
| Multi-AZ | No | Yes | Yes |
| Automatic Failover | No | Yes | Yes |
| Snapshot Retention | 1 day | 7 days | 14 days |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
| random | >= 3.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix for all resources | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| subnet_ids | List of subnet IDs for the subnet group | `list(string)` | n/a | yes |
| security_group_ids | List of security group IDs | `list(string)` | n/a | yes |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| engine_version | Redis engine version | `string` | `"7.1"` | no |
| port | Redis port | `number` | `6379` | no |
| node_type | Node type (overrides tier default) | `string` | `null` | no |
| num_cache_nodes | Number of cache nodes (for non-cluster mode) | `number` | `null` | no |
| parameter_group_family | Parameter group family | `string` | `"redis7"` | no |
| cluster_mode_enabled | Enable cluster mode | `bool` | `null` | no |
| num_node_groups | Number of node groups (shards) for cluster mode | `number` | `null` | no |
| replicas_per_node_group | Number of replicas per node group | `number` | `null` | no |
| multi_az_enabled | Enable Multi-AZ | `bool` | `null` | no |
| automatic_failover_enabled | Enable automatic failover | `bool` | `null` | no |
| at_rest_encryption_enabled | Enable encryption at rest | `bool` | `true` | no |
| transit_encryption_enabled | Enable encryption in transit | `bool` | `true` | no |
| kms_key_id | KMS key ID for encryption | `string` | `null` | no |
| auth_token | Auth token for Redis AUTH | `string` | `null` | no |
| snapshot_retention_limit | Number of days to retain snapshots | `number` | `null` | no |
| snapshot_window | Daily time range for snapshots | `string` | `"03:00-04:00"` | no |
| maintenance_window | Weekly maintenance window | `string` | `"mon:04:00-mon:05:00"` | no |
| final_snapshot_identifier | Final snapshot identifier on deletion | `string` | `null` | no |
| parameters | List of Redis parameters | `list(object)` | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Replication group ID |
| arn | Replication group ARN |
| name | Replication group ID |
| replication_group_id | Replication group ID |
| primary_endpoint_address | Primary endpoint address (for non-cluster mode) |
| reader_endpoint_address | Reader endpoint address (for non-cluster mode) |
| configuration_endpoint_address | Configuration endpoint address (for cluster mode) |
| port | Redis port |
| endpoint | Primary endpoint (address:port) |
| connection_url | Redis connection URL |
| auth_token | Auth token (sensitive) |
| auth_token_enabled | Whether auth token is enabled |
| config | Resolved configuration summary |
| security_group_ids | Security group IDs (passthrough) |
| subnet_group_name | Subnet group name |
| parameter_group_name | Parameter group name |

## Notes

- **Cluster Mode**: When enabled, uses sharding for horizontal scaling. The `configuration_endpoint_address` should be used for connection.
- **Non-Cluster Mode**: Uses replication for high availability. The `primary_endpoint_address` is for writes, `reader_endpoint_address` for reads.
- **Auth Token**: Automatically generated if transit encryption is enabled and no token is provided.
- **Automatic Failover**: Only enabled when there are multiple nodes (cluster mode or num_cache_nodes > 1).
