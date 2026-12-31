# SSM Parameter

Creates one parameter in AWS Systems Manager Parameter Store.

## Usage

### Plain value

```hcl
module "log_level" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/ssm-parameter?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "basic"

  parameter_name  = "/myapp/dev/log_level"
  value           = "info"
  allowed_pattern = "^(debug|info|warn|error)$"
}
```

### Encrypted value

```hcl
module "api_key" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/ssm-parameter?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  parameter_name = "/myapp/production/api_key"
  value          = var.api_key
  kms_key_id     = module.kms.arn # leave it out to use the AWS managed key
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Type | String | String | SecureString | SecureString |
| Parameter tier | Standard | Standard | Advanced | Advanced |

## Notes

- The value is stored in the Terraform state, even with `SecureString`. Encrypt the state and limit who can read it. For credentials that rotate, prefer [secrets-manager](../../secrets/secrets-manager/).
- Advanced parameters are charged per month, and a parameter cannot go back from Advanced to Standard.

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
| parameter_name | The full parameter path in Parameter Store (e.g., /app/config/db_host) | `string` | n/a | yes |
| value | The value of the parameter | `string` | n/a | yes |
| allowed_pattern | Regex pattern for validating the parameter value | `string` | `null` | no |
| description | Description of the parameter | `string` | `null` | no |
| kms_key_id | KMS key ID or ARN for SecureString encryption (overrides tier default) | `string` | `null` | no |
| ssm_tier | SSM parameter tier: Standard, Advanced, or Intelligent-Tiering (overrides tier default) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |
| type | Parameter type: String, StringList, or SecureString (overrides tier default) | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | SSM parameter ARN |
| config | Resolved configuration for this SSM parameter |
| id | SSM parameter ID |
| name | SSM parameter name (path) |
<!-- END_TF_DOCS -->
