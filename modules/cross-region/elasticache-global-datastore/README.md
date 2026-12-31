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
| primary_replication_group_id | ID of the primary ElastiCache replication group | `string` | n/a | yes |
| create_secondary | Create a secondary replication group in another region | `bool` | `true` | no |
| destination_region | Region of the resources on the destination side. When null, they are created in the region of the provider, which is the same region as the source | `string` | `null` | no |
| secondary_kms_key_id | KMS key ARN for the secondary replication group | `string` | `null` | no |
| secondary_node_type | Node type for the secondary replication group | `string` | `null` | no |
| secondary_num_cache_clusters | Number of cache clusters in the secondary replication group | `number` | `1` | no |
| secondary_security_group_ids | Security group IDs for the secondary replication group | `list(string)` | `[]` | no |
| secondary_subnet_group_name | Subnet group name for the secondary replication group | `string` | `null` | no |
| suffix | Suffix for the global datastore name | `string` | `"global"` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Global replication group ARN |
| config | Resolved configuration for this global datastore |
| global_replication_group_id | Full global replication group ID |
| id | Global replication group ID |
| name | Global replication group ID suffix |
| secondary_endpoint | Secondary replication group primary endpoint |
| secondary_replication_group_id | Secondary replication group ID |
<!-- END_TF_DOCS -->
