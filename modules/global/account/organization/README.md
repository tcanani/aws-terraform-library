# AWS Organizations Module

Manages AWS Organizations with organizational units, accounts, and service control policies.

## Features

- Organization creation with configurable feature set
- Organizational units (root and one level of nesting)
- Member account creation with OU placement
- Custom service control policies with target attachment
- Built-in SCP: Deny leave organization
- Built-in SCP: Deny root access in member accounts

## Usage

```hcl
module "organization" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/account/organization?ref=main"

  name        = "mycompany"
  environment = "production"
  tier        = "standard"

  accounts = {
    security = {
      email   = "aws-security@mycompany.com"
      ou_name = "security"
    }
    workload-dev = {
      email   = "aws-dev@mycompany.com"
      ou_name = "workloads"
    }
    workload-prod = {
      email   = "aws-prod@mycompany.com"
      ou_name = "workloads"
    }
  }
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| OUs | workloads | security, shared, workloads | security, shared, workloads, sandbox, suspended |
| Policy Types | SCP | SCP, Tag | SCP, Tag, Backup |
| Deny Root Access | No | Yes | Yes |
| Service Integrations | 2 | 5 | 8 |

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
| accounts | Map of accounts to create | <pre>map(object({<br/>    email                      = string<br/>    ou_name                    = optional(string) # OU to place this account in<br/>    iam_user_access_to_billing = optional(string, "ALLOW")<br/>    close_on_deletion          = optional(bool, false)<br/>    role_name                  = optional(string) # Default: OrganizationAccountAccessRole<br/>  }))</pre> | `{}` | no |
| aws_service_access_principals | List of AWS service principals to enable integration with Organizations | `list(string)` | `null` | no |
| create_deny_leave_org_scp | Create SCP that prevents accounts from leaving the organization | `bool` | `true` | no |
| create_deny_root_access_scp | Create SCP that denies root user access in member accounts | `bool` | `null` | no |
| enabled_policy_types | List of policy types to enable: SERVICE_CONTROL_POLICY, TAG_POLICY, BACKUP_POLICY, AISERVICES_OPT_OUT_POLICY | `list(string)` | `null` | no |
| feature_set | Feature set for the organization: ALL or CONSOLIDATED_BILLING | `string` | `"ALL"` | no |
| organizational_units | Map of organizational units to create under root | <pre>map(object({<br/>    parent_name = optional(string) # null = root, otherwise name of parent OU<br/>  }))</pre> | `null` | no |
| service_control_policies | Map of SCPs to create and attach | <pre>map(object({<br/>    description = optional(string, "")<br/>    content     = string # JSON policy document<br/>    target_ids  = list(string)<br/>  }))</pre> | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| account_arns | Map of account names to their ARNs |
| account_ids | Map of account names to their IDs |
| arn | Organization ARN |
| config | Resolved configuration for this organization |
| id | Organization ID |
| master_account_email | Master account email |
| master_account_id | Master account ID |
| name | Organization name (project name) |
| organizational_unit_arns | Map of OU names to their ARNs |
| organizational_unit_ids | Map of OU names to their IDs |
| root_id | Organization root ID |
<!-- END_TF_DOCS -->
