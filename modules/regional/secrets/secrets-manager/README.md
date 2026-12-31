# Secrets Manager Module

Terraform module for creating AWS Secrets Manager secrets with tier-based configuration, supporting password generation, rotation, KMS encryption, and cross-region replication.

## Features

- **Tier-based Configuration**: Preset configurations for starter, standard, and enterprise tiers
- **Password Generation**: Optionally generate random passwords as secret values
- **KMS Encryption**: Use custom KMS keys for encryption
- **Rotation**: Automatic secret rotation with Lambda
- **Cross-Region Replication**: Replicate secrets to other regions
- **Resource Policies**: Attach IAM resource policies to secrets

## Usage

### Basic (Starter Tier)

```hcl
module "secret" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/secrets/secrets-manager?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  secret_suffix = "database-credentials"
  secret_string = jsonencode({
    username = "admin"
    password = "mypassword123"
  })
}
```

### With Password Generation

```hcl
module "secret" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/secrets/secrets-manager?ref=main"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"

  secret_suffix     = "api-key"
  generate_password = true
  password_length   = 64
  password_special  = false
}

# Access the generated password
output "api_key" {
  value     = module.secret.secret_value
  sensitive = true
}
```

### Enterprise Tier with KMS and Replication

```hcl
module "secret" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/secrets/secrets-manager?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  secret_suffix = "master-credentials"
  secret_string = jsonencode({
    username = "admin"
    password = var.master_password
  })

  # KMS encryption
  kms_key_id = module.kms.key_arn

  # Cross-region replication
  replica_regions = [
    {
      region     = "eu-west-1"
      kms_key_id = var.eu_kms_key_id
    }
  ]
}
```

### With Rotation

```hcl
module "secret" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/secrets/secrets-manager?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  secret_suffix = "rds-credentials"
  secret_string = jsonencode({
    username = "admin"
    password = var.db_password
    engine   = "postgresql"
    host     = module.rds.endpoint
    port     = 5432
    dbname   = "myapp"
  })

  # Rotation configuration
  rotation_enabled    = true
  rotation_lambda_arn = aws_lambda_function.rotate_secret.arn
  rotation_days       = 7
}
```

### With Resource Policy

```hcl
module "secret" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/secrets/secrets-manager?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  secret_suffix     = "shared-secret"
  generate_password = true

  # Allow cross-account access
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::123456789012:root"
        }
        Action   = "secretsmanager:GetSecretValue"
        Resource = "*"
      }
    ]
  })
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Recovery Window | 7 days | 14 days | 30 days |
| Rotation Enabled | No | No | No* |
| Rotation Frequency | 30 days | 30 days | 7 days |
| Replication | No | No | No* |

*Rotation requires a Lambda ARN; Replication requires explicit regions.

## Notes

- **Secret Naming**: Secret name is `{name}/{environment}/{secret_suffix}` (suffix is optional)
- **Password Generation**: Use `generate_password = true` to auto-generate a secure password
- **Rotation**: Requires a Lambda function configured for the specific secret type
- **Recovery Window**: Set to 0 to force immediate deletion (use with caution)
- **Replication**: Requires KMS keys in the target regions if using CMK encryption
- **Secret Value**: The module ignores changes to secret values after initial creation

## Common Patterns

### Database Credentials

```hcl
module "db_secret" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/secrets/secrets-manager?ref=main"

  name          = "myapp"
  environment   = "production"
  tier          = "enterprise"
  secret_suffix = "rds-postgres"

  secret_string = jsonencode({
    username            = "admin"
    password            = module.rds.master_password
    engine              = "postgres"
    host                = module.rds.endpoint
    port                = 5432
    dbname              = module.rds.database_name
    dbClusterIdentifier = module.rds.cluster_identifier
  })

  kms_key_id = module.kms.key_arn
}
```

### API Keys

```hcl
module "api_secret" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/secrets/secrets-manager?ref=main"

  name          = "myapp"
  environment   = "production"
  tier          = "standard"
  secret_suffix = "stripe-api-key"

  secret_string = var.stripe_api_key
  kms_key_id    = module.kms.key_arn
}
```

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
| description | Description of the secret | `string` | `null` | no |
| force_overwrite_replica_secret | Force overwriting a secret with the same name in the destination region during replication | `bool` | `false` | no |
| generate_password | Generate a random password as the secret value | `bool` | `false` | no |
| kms_key_id | KMS key ID for encryption (default uses AWS managed key) | `string` | `null` | no |
| password_length | Length of generated password | `number` | `32` | no |
| password_override_special | Supply your own list of special characters for generated password | `string` | `"!@#$%&*()-_=+[]{}<>:?"` | no |
| password_special | Include special characters in generated password | `bool` | `true` | no |
| policy | Resource policy JSON document | `string` | `null` | no |
| recovery_window_in_days | Number of days that AWS Secrets Manager waits before deleting the secret (overrides tier default) | `number` | `null` | no |
| replica_regions | List of regions to replicate the secret to (overrides tier default) | <pre>list(object({<br/>    region     = string<br/>    kms_key_id = optional(string)<br/>  }))</pre> | `null` | no |
| rotation_days | Number of days between automatic rotations (overrides tier default) | `number` | `null` | no |
| rotation_enabled | Enable automatic rotation (overrides tier default) | `bool` | `null` | no |
| rotation_lambda_arn | ARN of the Lambda function for rotation | `string` | `null` | no |
| secret_binary | Secret value as binary (mutually exclusive with secret_string and generate_password) | `string` | `null` | no |
| secret_string | Secret value as string (mutually exclusive with secret_binary and generate_password) | `string` | `null` | no |
| secret_suffix | Optional suffix for secret name (secret name will be: name/environment/suffix) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Secret ARN |
| config | Resolved configuration for this secret |
| id | Secret ID |
| name | Secret name |
| replica_arns | Map of replica region to ARN |
| secret_name | Secret name (alias) |
| secret_value | Secret value (only for generated passwords, use with caution) |
| version_id | Secret version ID |
| version_stage | Secret version stage |
<!-- END_TF_DOCS -->
