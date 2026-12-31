# Cognito

Creates an Amazon Cognito user pool, an app client and, optionally, the hosted sign-in domain.

## Features

- Password policy, MFA and threat protection set by tier
- App client with OAuth 2.0 flows and token lifetimes
- Lambda triggers and custom attributes
- Hosted sign-in domain when `domain_prefix` is set

## Usage

### Web application

```hcl
module "auth" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/cognito?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  domain_prefix = "myapp-login"
  callback_urls = ["https://myapp.example.com/callback"]
  logout_urls   = ["https://myapp.example.com/logout"]
}
```

### Service to service

```hcl
module "auth" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/cognito?ref=main"

  name        = "partners"
  environment = "production"
  tier        = "standard"

  generate_secret      = true
  allowed_oauth_flows  = ["client_credentials"]
  allowed_oauth_scopes = ["orders/read"] # a scope of a resource server you create
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| MFA | Off | Optional | Optional | Required |
| Minimum password length | 8 | 8 | 12 | 12 |
| Uppercase required | No | Yes | Yes | Yes |
| Symbols required | No | No | Yes | Yes |
| Threat protection | Off | Off | Audit | Enforced |

## Notes

- The `config` output is sensitive because it holds the client secret, which is also stored in the Terraform state.
- `domain_prefix` must be unique in the AWS region.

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
| access_token_validity | Access token validity in hours | `number` | `1` | no |
| advanced_security_mode | Advanced security mode: OFF, AUDIT, or ENFORCED (overrides tier default) | `string` | `null` | no |
| allowed_oauth_flows | List of allowed OAuth flows (code, implicit, client_credentials) | `list(string)` | <pre>[<br/>  "code"<br/>]</pre> | no |
| allowed_oauth_flows_user_pool_client | Whether the client is allowed to use OAuth flows | `bool` | `true` | no |
| allowed_oauth_scopes | List of allowed OAuth scopes | `list(string)` | <pre>[<br/>  "openid",<br/>  "email",<br/>  "profile"<br/>]</pre> | no |
| auto_verified_attributes | Attributes to auto-verify (email, phone_number) | `list(string)` | <pre>[<br/>  "email"<br/>]</pre> | no |
| callback_urls | List of allowed callback URLs for the user pool client | `list(string)` | `[]` | no |
| domain_prefix | Domain prefix for the Cognito hosted UI (creates user pool domain if provided) | `string` | `null` | no |
| explicit_auth_flows | List of explicit authentication flows | `list(string)` | <pre>[<br/>  "ALLOW_USER_PASSWORD_AUTH",<br/>  "ALLOW_REFRESH_TOKEN_AUTH"<br/>]</pre> | no |
| generate_secret | Whether to generate a client secret | `bool` | `false` | no |
| id_token_validity | ID token validity in hours | `number` | `1` | no |
| lambda_config | Map of Lambda trigger name to Lambda function ARN (e.g., { pre_sign_up = "arn:..." }) | `map(string)` | `{}` | no |
| logout_urls | List of allowed logout URLs for the user pool client | `list(string)` | `[]` | no |
| mfa_configuration | MFA configuration: OFF, OPTIONAL, or ON (overrides tier default) | `string` | `null` | no |
| password_min_length | Minimum password length (overrides tier default) | `number` | `null` | no |
| password_require_lowercase | Require at least one lowercase letter (overrides tier default) | `bool` | `null` | no |
| password_require_numbers | Require at least one number (overrides tier default) | `bool` | `null` | no |
| password_require_symbols | Require at least one symbol (overrides tier default) | `bool` | `null` | no |
| password_require_uppercase | Require at least one uppercase letter (overrides tier default) | `bool` | `null` | no |
| refresh_token_validity | Refresh token validity in days | `number` | `30` | no |
| schema_attributes | Custom schema attributes for the user pool | <pre>list(object({<br/>    name     = string<br/>    type     = string<br/>    required = bool<br/>    mutable  = bool<br/>  }))</pre> | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Cognito User Pool ARN |
| config | Resolved configuration for this Cognito User Pool |
| id | Cognito User Pool ID |
| name | Cognito User Pool name |
<!-- END_TF_DOCS -->
