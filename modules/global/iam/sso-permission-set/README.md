# SSO Permission Set Module

Creates an AWS IAM Identity Center (SSO) permission set with managed policies, inline policies, customer managed policies, permissions boundaries, and account assignments.

## Features

- Configurable session duration by tier
- AWS managed policy attachments
- Inline policy support
- Customer managed policy attachments
- Permissions boundary support (Enterprise)
- Account assignments with GROUP or USER principals
- Relay state URL support

## Usage

### Basic (with tier)

```hcl
module "admin_permission_set" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/sso-permission-set?ref=main"

  name        = "admin"
  environment = "production"
  tier        = "standard"

  instance_arn = tolist(data.aws_ssoadmin_instances.this.arns)[0]

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AdministratorAccess",
  ]

  account_assignments = [
    {
      account_id   = "123456789012"
      principal_id = "a1b2c3d4-5678-90ab-cdef-EXAMPLE11111"
    },
  ]
}
```

### Read-Only with Multiple Accounts

```hcl
module "readonly_permission_set" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/sso-permission-set?ref=main"

  name        = "readonly"
  environment = "production"
  tier        = "standard"

  instance_arn = tolist(data.aws_ssoadmin_instances.this.arns)[0]

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/ReadOnlyAccess",
  ]

  account_assignments = [
    {
      account_id   = "111111111111"
      principal_id = "a1b2c3d4-5678-90ab-cdef-EXAMPLE11111"
    },
    {
      account_id   = "222222222222"
      principal_id = "a1b2c3d4-5678-90ab-cdef-EXAMPLE11111"
    },
  ]
}
```

### Enterprise with Inline Policy and Permissions Boundary

```hcl
module "developer_permission_set" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/sso-permission-set?ref=main"

  name        = "developer"
  environment = "production"
  tier        = "enterprise"

  instance_arn = tolist(data.aws_ssoadmin_instances.this.arns)[0]

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/PowerUserAccess",
  ]

  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Deny"
        Action   = ["iam:*"]
        Resource = "*"
      }
    ]
  })

  permissions_boundary = {
    managed_policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
  }

  account_assignments = [
    {
      account_id   = "123456789012"
      principal_id = "a1b2c3d4-5678-90ab-cdef-EXAMPLE22222"
    },
  ]
}
```

### With Customer Managed Policies

```hcl
module "custom_permission_set" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/sso-permission-set?ref=main"

  name        = "custom"
  environment = "production"
  tier        = "standard"

  instance_arn = tolist(data.aws_ssoadmin_instances.this.arns)[0]

  customer_managed_policy_references = [
    {
      name = "CustomDeveloperPolicy"
      path = "/"
    },
  ]

  account_assignments = [
    {
      account_id     = "123456789012"
      principal_type = "USER"
      principal_id   = "a1b2c3d4-5678-90ab-cdef-EXAMPLE33333"
    },
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Session Duration | 1 hour (PT1H) | 4 hours (PT4H) | 8 hours (PT8H) |

## Notes

### SSO Instance ARN

You can get the SSO instance ARN using:

```hcl
data "aws_ssoadmin_instances" "this" {}

# Use: tolist(data.aws_ssoadmin_instances.this.arns)[0]
```

### Account Assignments

Each assignment links a permission set to an account with a principal (group or user). The `principal_id` is the Identity Store group/user ID, not the name.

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
| instance_arn | ARN of the SSO instance | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| account_assignments | List of account assignments for this permission set | <pre>list(object({<br/>    account_id     = string<br/>    principal_type = optional(string, "GROUP")<br/>    principal_id   = string<br/>  }))</pre> | `[]` | no |
| customer_managed_policy_references | List of customer managed policy references | <pre>list(object({<br/>    name = string<br/>    path = optional(string, "/")<br/>  }))</pre> | `[]` | no |
| description | Description of the permission set | `string` | `null` | no |
| inline_policy | Inline policy JSON document | `string` | `null` | no |
| managed_policy_arns | List of AWS managed policy ARNs to attach | `list(string)` | `[]` | no |
| permissions_boundary | Permissions boundary configuration | <pre>object({<br/>    managed_policy_arn = optional(string)<br/>    customer_managed_policy_reference = optional(object({<br/>      name = string<br/>      path = optional(string, "/")<br/>    }))<br/>  })</pre> | `null` | no |
| relay_state | Relay state URL for the permission set | `string` | `null` | no |
| session_duration | Session duration in ISO-8601 format (overrides tier default, e.g. PT1H, PT4H, PT8H) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Permission set ARN |
| config | Resolved configuration for this SSO permission set |
| id | Permission set ID |
| name | Permission set name |
<!-- END_TF_DOCS -->
