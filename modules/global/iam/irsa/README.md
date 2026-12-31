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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/irsa?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/irsa?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/iam/irsa?ref=main"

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
| oidc_provider_arn | ARN of the OIDC provider from the EKS cluster | `string` | n/a | yes |
| oidc_provider_url | URL of the OIDC provider without the https:// prefix | `string` | n/a | yes |
| service_account_name | Kubernetes ServiceAccount name | `string` | n/a | yes |
| additional_oidc_conditions | Additional conditions to add to the OIDC trust policy (key = condition key, value = condition value) | `map(string)` | `{}` | no |
| force_detach_policies | Whether to force detach policies before destroying the role (overrides tier default) | `bool` | `null` | no |
| inline_policies | Map of inline policy names to JSON policy documents | `map(string)` | `{}` | no |
| managed_policy_arns | List of managed IAM policy ARNs to attach to the role | `list(string)` | `[]` | no |
| max_session_duration | Maximum session duration in seconds (overrides tier default) | `number` | `null` | no |
| permissions_boundary_arn | ARN of the permissions boundary policy to attach to the role | `string` | `null` | no |
| service_account_namespace | Kubernetes namespace for the ServiceAccount | `string` | `"default"` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | IAM role ARN |
| config | Resolved configuration for this IRSA role |
| id | IAM role ID |
| name | IAM role name |
<!-- END_TF_DOCS -->
