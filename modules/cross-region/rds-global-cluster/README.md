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
  source = "path/to/modules/regional/data/rds-aurora"
  # ... primary cluster config
}

# Global cluster with secondary (us-west-2)
module "global_db" {
  source = "path/to/modules/cross-region/rds-global-cluster"

  providers = {
    aws = aws.secondary  # Provider for secondary region
  }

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
- The caller must configure provider aliases for cross-region resources
- During failover, promote the secondary cluster to standalone
