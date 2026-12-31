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
