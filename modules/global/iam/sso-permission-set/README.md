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
  source = "../../modules/global/iam/sso-permission-set"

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
  source = "../../modules/global/iam/sso-permission-set"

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
  source = "../../modules/global/iam/sso-permission-set"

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
  source = "../../modules/global/iam/sso-permission-set"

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
| instance_arn | SSO instance ARN | `string` | n/a | yes |
| description | Permission set description | `string` | auto | no |
| session_duration | Session duration (ISO-8601) | `string` | tier default | no |
| relay_state | Relay state URL | `string` | `null` | no |
| managed_policy_arns | AWS managed policy ARNs | `list(string)` | `[]` | no |
| inline_policy | Inline policy JSON | `string` | `null` | no |
| customer_managed_policy_references | Customer managed policies | `list(object)` | `[]` | no |
| permissions_boundary | Permissions boundary config | `object` | `null` | no |
| account_assignments | Account assignments | `list(object)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Permission set ID |
| arn | Permission set ARN |
| name | Permission set name |
| config | Resolved configuration (instance_arn, session_duration, created_date) |

## Notes

### SSO Instance ARN

You can get the SSO instance ARN using:

```hcl
data "aws_ssoadmin_instances" "this" {}

# Use: tolist(data.aws_ssoadmin_instances.this.arns)[0]
```

### Account Assignments

Each assignment links a permission set to an account with a principal (group or user). The `principal_id` is the Identity Store group/user ID, not the name.
