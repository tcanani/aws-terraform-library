# KMS Module

Creates a KMS key with configurable key policy, rotation, and optional multi-region support.

## Features

- Symmetric and asymmetric keys
- Automatic key rotation
- Multi-region keys (Enterprise)
- Configurable key policy
- Key administrators and users
- Service principal access
- Grants for fine-grained access
- Alias creation

## Usage

### Basic (with tier)

```hcl
module "kms" {
  source = "../../modules/regional/security/kms"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### For RDS Encryption

```hcl
module "rds_kms" {
  source = "../../modules/regional/security/kms"

  name        = "myapp-rds"
  environment = "production"
  tier        = "standard"

  description = "KMS key for RDS encryption"

  # Allow RDS service to use the key
  key_service_users = [
    "rds.amazonaws.com"
  ]
}
```

### For S3 Encryption

```hcl
module "s3_kms" {
  source = "../../modules/regional/security/kms"

  name        = "myapp-s3"
  environment = "production"
  tier        = "standard"

  description = "KMS key for S3 bucket encryption"

  key_users = [
    "arn:aws:iam::123456789012:role/my-app-role"
  ]
}
```

### For CloudWatch Logs

```hcl
module "logs_kms" {
  source = "../../modules/regional/security/kms"

  name        = "myapp-logs"
  environment = "production"
  tier        = "standard"

  description = "KMS key for CloudWatch Logs encryption"

  key_service_users = [
    "logs.us-east-1.amazonaws.com"
  ]
}
```

### Enterprise Multi-Region

```hcl
module "kms" {
  source = "../../modules/regional/security/kms"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"  # Enables multi-region by default

  description = "Multi-region primary key for cross-region encryption"
}
```

### With Grants

```hcl
module "kms" {
  source = "../../modules/regional/security/kms"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  grants = [
    {
      name              = "lambda-encrypt"
      grantee_principal = "arn:aws:iam::123456789012:role/lambda-role"
      operations        = ["Encrypt", "Decrypt", "GenerateDataKey"]
    }
  ]
}
```

### Custom Key Policy

```hcl
module "kms" {
  source = "../../modules/regional/security/kms"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  enable_default_policy = false
  key_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CustomPolicy"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::123456789012:root"
        }
        Action   = "kms:*"
        Resource = "*"
      }
    ]
  })
}
```

### Asymmetric Key (for signing)

```hcl
module "signing_key" {
  source = "../../modules/regional/security/kms"

  name        = "myapp-signing"
  environment = "production"
  tier        = "standard"

  key_usage = "SIGN_VERIFY"
  key_spec  = "RSA_2048"

  # Note: Key rotation not supported for asymmetric keys
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Key Rotation | Yes | Yes | Yes |
| Deletion Window | 7 days | 14 days | 30 days |
| Multi-Region | No | No | Yes |

## Key Specs

| Type | Specs |
|------|-------|
| Symmetric | `SYMMETRIC_DEFAULT` |
| RSA | `RSA_2048`, `RSA_3072`, `RSA_4096` |
| ECC | `ECC_NIST_P256`, `ECC_NIST_P384`, `ECC_NIST_P521`, `ECC_SECG_P256K1` |
| HMAC | `HMAC_224`, `HMAC_256`, `HMAC_384`, `HMAC_512` |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| description | Key description | `string` | auto | no |
| key_usage | ENCRYPT_DECRYPT, SIGN_VERIFY, GENERATE_VERIFY_MAC | `string` | `"ENCRYPT_DECRYPT"` | no |
| key_spec | Key specification | `string` | `"SYMMETRIC_DEFAULT"` | no |
| enable_key_rotation | Enable rotation | `bool` | tier default | no |
| rotation_period_in_days | Rotation period (90-2560) | `number` | `365` | no |
| deletion_window_in_days | Deletion window (7-30) | `number` | tier default | no |
| multi_region | Create multi-region key | `bool` | tier default | no |
| create_alias | Create alias | `bool` | `true` | no |
| alias_name | Alias name | `string` | auto | no |
| key_policy | Custom key policy JSON | `string` | `null` | no |
| key_administrators | IAM ARNs for key admin | `list(string)` | `[]` | no |
| key_users | IAM ARNs for key usage | `list(string)` | `[]` | no |
| key_service_users | Service principals | `list(string)` | `[]` | no |
| grants | List of grants | `list(object)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | KMS key ID |
| arn | KMS key ARN |
| key_id | KMS key ID (alias) |
| alias_arn | Alias ARN |
| alias_name | Alias name |
| config | Resolved configuration |

## Notes

### Key Rotation

- Only supported for symmetric keys (`SYMMETRIC_DEFAULT`)
- AWS automatically rotates the key material every year (or custom period)
- Previous key material is preserved for decryption

### Multi-Region Keys

Multi-region keys allow you to replicate keys to other regions for:
- Cross-region encryption/decryption
- Disaster recovery
- Lower latency in multiple regions

Create replicas using `aws_kms_replica_key` resource.
