# Secrets Manager Replication Module

Adds cross-region replicas to existing Secrets Manager secrets for disaster recovery.

## Features

- Multi-region replication for existing secrets
- Per-region KMS key support
- Batch replication of multiple secrets to multiple regions

## Usage

```hcl
module "secrets_replication" {
  source = "path/to/modules/cross-region/secrets-replication"

  name        = "myapp"
  environment = "production"

  secret_ids = [
    module.data.database_secret_arn,
    module.data.cache_secret_arn,
  ]

  replica_regions = [
    {
      region     = "us-west-2"
      kms_key_id = module.secondary_kms.key_arn
    }
  ]
}
```

## Notes

- Source secrets must exist before adding replicas
- Secrets Manager handles replication automatically after configuration
- Replica secrets are read-only in the secondary region until failover
