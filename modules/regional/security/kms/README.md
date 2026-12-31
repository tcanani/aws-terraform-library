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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/kms?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### For RDS Encryption

```hcl
module "rds_kms" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/kms?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/kms?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/kms?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/kms?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"  # Enables multi-region by default

  description = "Multi-region primary key for cross-region encryption"
}
```

### With Grants

```hcl
module "kms" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/kms?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/kms?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/kms?ref=main"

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
| alias_name | Alias name (without alias/ prefix, auto-generated if not provided) | `string` | `null` | no |
| create_alias | Create an alias for the key | `bool` | `true` | no |
| deletion_window_in_days | Waiting period before key deletion (7-30 days, overrides tier default) | `number` | `null` | no |
| description | Description of the KMS key | `string` | `null` | no |
| enable_default_policy | Enable default key policy allowing root account full access | `bool` | `true` | no |
| enable_key_rotation | Enable automatic key rotation (overrides tier default) | `bool` | `null` | no |
| grants | List of grants to create for the key | <pre>list(object({<br/>    name              = string<br/>    grantee_principal = string<br/>    operations        = list(string)<br/>    constraints = optional(object({<br/>      encryption_context_equals = optional(map(string))<br/>      encryption_context_subset = optional(map(string))<br/>    }))<br/>  }))</pre> | `[]` | no |
| is_enabled | Whether the key is enabled | `bool` | `true` | no |
| key_administrators | List of IAM ARNs that can administer the key | `list(string)` | `[]` | no |
| key_policy | Custom key policy JSON (uses default policy if not provided) | `string` | `null` | no |
| key_service_users | List of AWS service principals that can use the key (e.g., logs.region.amazonaws.com) | `list(string)` | `[]` | no |
| key_spec | Key spec for cryptographic operations | `string` | `"SYMMETRIC_DEFAULT"` | no |
| key_usage | Key usage: ENCRYPT_DECRYPT, SIGN_VERIFY, or GENERATE_VERIFY_MAC | `string` | `"ENCRYPT_DECRYPT"` | no |
| key_users | List of IAM ARNs that can use the key for cryptographic operations | `list(string)` | `[]` | no |
| multi_region | Create a multi-region primary key (overrides tier default) | `bool` | `null` | no |
| rotation_period_in_days | Key rotation period in days (90-2560) | `number` | `365` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| alias_arn | KMS alias ARN |
| alias_name | KMS alias name (without alias/ prefix) |
| arn | KMS key ARN |
| config | Resolved configuration for this KMS key |
| id | KMS key ID |
| key_arn | KMS key ARN (alias for arn, for clarity in encryption configs) |
| key_id | KMS key ID (alias for id) |
| name | KMS key alias name |
<!-- END_TF_DOCS -->
