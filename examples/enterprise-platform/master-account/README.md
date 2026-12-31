# Enterprise Platform - Management Account

Step 1 of 3. Creates the organization and the security controls that apply to every account. See the [overview](../).

## What's Included

- AWS Organizations, with organizational units, service control policies and two accounts
- CloudTrail for the whole organization
- Security Hub
- Account baseline

## Prerequisites

- Terraform >= 1.14.0
- Credentials of the management account
- Two e-mail addresses not used by any other AWS account

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Inputs

| Name | Description | Required |
|------|-------------|:--------:|
| `shared_account_email` | E-mail of the shared services account | yes |
| `app_account_email` | E-mail of the application account | yes |
| `aws_region` | AWS region (default `us-east-1`) | no |
| `name` | Project name (default `enterprise`) | no |
| `environment` | Environment (default `production`) | no |

## Next Step

Use the `shared_account_id` and `app_account_id` outputs to configure access to the two new accounts, then deploy [shared-account](../shared-account/).
