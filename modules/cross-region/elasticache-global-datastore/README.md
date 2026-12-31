# ElastiCache Global Datastore Module

Creates an ElastiCache Global Datastore for cross-region Redis replication with sub-second latency.

## Features

- Global Replication Group from existing primary
- Secondary replication group in target region
- Encryption support with per-region KMS keys

## Usage

```hcl
# Primary Redis (us-east-1)
module "primary_cache" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/elasticache-redis?ref=main"
  # ... primary config
}

# Global Datastore with secondary (us-west-2)
module "global_cache" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/elasticache-global-datastore?ref=main"

  destination_region = "us-west-2"

  name        = "myapp"
  environment = "production"

  primary_replication_group_id = module.primary_cache.id

  secondary_subnet_group_name  = module.secondary_network.cache_subnet_group_name
  secondary_security_group_ids = [module.secondary_network.cache_security_group_id]
  secondary_node_type          = "cache.r6g.large"
  secondary_kms_key_id         = module.secondary_kms.key_arn
}
```

## Notes

- Primary replication group must have cluster mode enabled or be a single-shard setup
- Use the provider of the source region. `destination_region` places the destination resources, so no provider alias is needed
