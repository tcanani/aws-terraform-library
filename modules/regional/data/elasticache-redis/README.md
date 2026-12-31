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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/elasticache-redis?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.cache_sg.id]
}
```

### Standard Tier (Multi-AZ with Failover)

```hcl
module "redis" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/elasticache-redis?ref=main"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.cache_sg.id]

  # Optional: Custom KMS key
  kms_key_id = module.kms.key_arn
}
```

### Enterprise Tier (Cluster Mode)

```hcl
module "redis" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/elasticache-redis?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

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

### Valkey

Valkey is the open source fork of Redis. AWS charges 20% less per node for it, and Redis clients work without changes.

```hcl
module "cache" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/elasticache-redis?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
  engine      = "valkey"

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.cache_sg.id]
}
```

### Custom Configuration

```hcl
module "redis" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/elasticache-redis?ref=main"

  name        = "myapp"
  environment = "production"
  # tier = null (default) for custom configuration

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

## Notes

- **Cluster Mode**: When enabled, uses sharding for horizontal scaling. The `configuration_endpoint_address` should be used for connection.
- **Non-Cluster Mode**: Uses replication for high availability. The `primary_endpoint_address` is for writes, `reader_endpoint_address` for reads.
- **Auth Token**: Automatically generated if transit encryption is enabled and no token is provided.
- **Automatic Failover**: Only enabled when there are multiple nodes (cluster mode or num_cache_nodes > 1).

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
| security_group_ids | List of security group IDs | `list(string)` | n/a | yes |
| subnet_ids | List of subnet IDs for the subnet group (typically data subnets) | `list(string)` | n/a | yes |
| at_rest_encryption_enabled | Enable encryption at rest | `bool` | `true` | no |
| auth_token | Auth token for Redis AUTH (generated if transit encryption enabled and not provided) | `string` | `null` | no |
| automatic_failover_enabled | Enable automatic failover (requires multi-node) | `bool` | `null` | no |
| cluster_mode_enabled | Enable cluster mode (overrides tier default) | `bool` | `null` | no |
| engine | Cache engine: redis or valkey. Valkey speaks the same protocol and costs less per node | `string` | `"redis"` | no |
| engine_version | Engine version (default: 7.1 for Redis, 8.2 for Valkey) | `string` | `null` | no |
| final_snapshot_identifier | Final snapshot identifier on deletion | `string` | `null` | no |
| kms_key_id | KMS key ID for encryption | `string` | `null` | no |
| maintenance_window | Weekly maintenance window (e.g., mon:04:00-mon:05:00) | `string` | `"mon:04:00-mon:05:00"` | no |
| multi_az_enabled | Enable Multi-AZ (overrides tier default) | `bool` | `null` | no |
| node_type | Node type (overrides tier default) | `string` | `null` | no |
| num_cache_nodes | Number of cache nodes (for non-cluster mode, overrides tier default) | `number` | `null` | no |
| num_node_groups | Number of node groups (shards) for cluster mode | `number` | `null` | no |
| parameter_group_family | Parameter group family (default: the one of the engine version, such as redis7 or valkey8) | `string` | `null` | no |
| parameters | List of Redis parameters | <pre>list(object({<br/>    name  = string<br/>    value = string<br/>  }))</pre> | `[]` | no |
| port | Redis port | `number` | `6379` | no |
| replicas_per_node_group | Number of replicas per node group for cluster mode | `number` | `null` | no |
| snapshot_retention_limit | Number of days to retain snapshots (overrides tier default) | `number` | `null` | no |
| snapshot_window | Daily time range for snapshots (e.g., 03:00-04:00) | `string` | `"03:00-04:00"` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| transit_encryption_enabled | Enable encryption in transit | `bool` | `true` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Replication group ARN |
| auth_token | Auth token (if transit encryption enabled) |
| auth_token_enabled | Whether auth token is enabled |
| config | Resolved configuration for this cluster |
| configuration_endpoint_address | Configuration endpoint address (for cluster mode) |
| connection_url | Connection URL (without auth token), rediss:// when transit encryption is on |
| endpoint | Primary endpoint (address:port) |
| id | Replication group ID |
| name | Replication group ID (alias for id) |
| parameter_group_name | Parameter group name |
| port | Redis port |
| primary_endpoint_address | Primary endpoint address (for non-cluster mode) |
| reader_endpoint_address | Reader endpoint address (for non-cluster mode) |
| replication_group_id | Replication group ID |
| security_group_ids | Security group IDs (passthrough) |
| subnet_group_name | Subnet group name |
<!-- END_TF_DOCS -->
