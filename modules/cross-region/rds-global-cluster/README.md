# RDS Global Cluster Module

Creates an Aurora Global Database for cross-region replication with automatic failover capability.

## Features

- Aurora Global Database creation from existing primary cluster
- Secondary cluster with configurable instance count and class
- Encryption support with per-region KMS keys
- Deletion protection

## Usage

```hcl
# Primary cluster (us-east-1)
module "primary_db" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-aurora?ref=main"
  # ... primary cluster config
}

# Global cluster with secondary (us-west-2)
module "global_db" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/rds-global-cluster?ref=main"

  destination_region = "us-west-2"

  name        = "myapp"
  environment = "production"

  source_cluster_arn = module.primary_db.arn
  engine             = "aurora-postgresql"

  secondary_cluster_db_subnet_group_name   = module.secondary_network.db_subnet_group_name
  secondary_cluster_vpc_security_group_ids = [module.secondary_network.database_security_group_id]
  secondary_instance_class                 = "db.r6g.large"
  secondary_instance_count                 = 1
  secondary_kms_key_id                     = module.secondary_kms.key_arn
}
```

## Notes

- The primary cluster must exist before creating the global cluster
- Use the provider of the source region. `destination_region` places the destination resources, so no provider alias is needed
- During failover, promote the secondary cluster to standalone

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
| source_cluster_arn | ARN of the primary Aurora cluster to add to the global database | `string` | n/a | yes |
| create_secondary_cluster | Create a secondary cluster in another region | `bool` | `true` | no |
| deletion_protection | Enable deletion protection for the global cluster | `bool` | `true` | no |
| destination_region | Region of the resources on the destination side. When null, they are created in the region of the provider, which is the same region as the source | `string` | `null` | no |
| engine | Database engine: aurora-postgresql or aurora-mysql | `string` | `"aurora-postgresql"` | no |
| engine_version | Database engine version | `string` | `null` | no |
| secondary_cluster_db_subnet_group_name | DB subnet group name for the secondary cluster | `string` | `null` | no |
| secondary_cluster_vpc_security_group_ids | Security group IDs for the secondary cluster | `list(string)` | `[]` | no |
| secondary_instance_class | Instance class for secondary cluster instances | `string` | `"db.r6g.large"` | no |
| secondary_instance_count | Number of instances in the secondary cluster | `number` | `1` | no |
| secondary_kms_key_id | KMS key ARN for encrypting the secondary cluster | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Global cluster ARN |
| config | Resolved configuration for this global cluster |
| id | Global cluster identifier |
| name | Global cluster identifier |
| secondary_cluster_arn | Secondary cluster ARN |
| secondary_cluster_endpoint | Secondary cluster writer endpoint |
| secondary_cluster_id | Secondary cluster identifier |
| secondary_cluster_port | Secondary cluster port |
| secondary_cluster_reader_endpoint | Secondary cluster reader endpoint |
<!-- END_TF_DOCS -->
