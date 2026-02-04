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
  source = "path/to/modules/global/account/organization"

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
