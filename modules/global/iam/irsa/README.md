# IRSA Module

Creates an IAM role for Kubernetes Service Accounts using OIDC federation (IAM Roles for Service Accounts).

## Features

- OIDC-based trust policy for EKS service accounts
- Managed policy attachments via for_each
- Inline policies via for_each
- Tier-based session duration defaults
- Permissions boundary support
- Additional OIDC conditions for advanced use cases
- Automatic audience (sts.amazonaws.com) condition

## Usage

### Basic (with tier)

```hcl
module "irsa_app" {
  source = "../../modules/global/iam/irsa"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = module.eks.oidc_provider_url

  service_account_name      = "my-app"
  service_account_namespace = "default"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
  ]
}
```

### With Inline Policy

```hcl
module "irsa_worker" {
  source = "../../modules/global/iam/irsa"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = module.eks.oidc_provider_url

  service_account_name      = "queue-worker"
  service_account_namespace = "workers"

  inline_policies = {
    sqs-access = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
          Resource = "arn:aws:sqs:us-east-1:123456789012:my-queue"
        }
      ]
    })
  }
}
```

### Enterprise (long sessions, strict detach)

```hcl
module "irsa_admin" {
  source = "../../modules/global/iam/irsa"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = module.eks.oidc_provider_url

  service_account_name      = "cluster-admin"
  service_account_namespace = "kube-system"

  permissions_boundary_arn = "arn:aws:iam::123456789012:policy/boundary"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  ]
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|------|---------|----------|------------|
| Max Session Duration | 3600s (1h) | 3600s (1h) | 7200s (2h) | 43200s (12h) |
| Force Detach Policies | Yes | Yes | Yes | No |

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
| oidc_provider_arn | OIDC provider ARN from EKS | `string` | n/a | yes |
| oidc_provider_url | OIDC provider URL (without https://) | `string` | n/a | yes |
| service_account_name | K8s ServiceAccount name | `string` | n/a | yes |
| service_account_namespace | K8s namespace | `string` | `"default"` | no |
| managed_policy_arns | Managed policy ARNs | `list(string)` | `[]` | no |
| inline_policies | Inline policy name to JSON map | `map(string)` | `{}` | no |
| max_session_duration | Max session in seconds (3600-43200) | `number` | tier default | no |
| force_detach_policies | Force detach on destroy | `bool` | tier default | no |
| permissions_boundary_arn | Permissions boundary ARN | `string` | `null` | no |
| additional_oidc_conditions | Extra OIDC trust conditions | `map(string)` | `{}` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | IAM role ID |
| arn | IAM role ARN |
| name | IAM role name |
| config | Resolved configuration |
