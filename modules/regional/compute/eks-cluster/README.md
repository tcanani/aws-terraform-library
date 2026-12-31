# EKS Cluster Module

Creates an Amazon EKS cluster with IAM roles, OIDC provider for IRSA, control plane logging, and optional secrets encryption.

## Features

- EKS cluster with configurable Kubernetes version
- Automatic IAM role creation with required policies
- OIDC provider for IAM Roles for Service Accounts (IRSA)
- Control plane logging to CloudWatch
- Envelope encryption for Kubernetes secrets via KMS
- Configurable public/private API endpoint access
- Version support policy, authentication mode and access entries (opt-in)
- Tier-based defaults from basic to enterprise

## Usage

### Basic (with tier)

```hcl
module "eks_cluster" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-cluster?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  subnet_ids = module.vpc.private_subnet_ids
}
```

### Enterprise (private endpoint only)

```hcl
module "eks_cluster" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-cluster?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.sg.id]
  kms_key_arn        = module.kms.arn
}
```

### Custom Configuration

```hcl
module "eks_cluster" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-cluster?ref=main"

  name        = "myapp"
  environment = "dev"

  subnet_ids                = module.vpc.private_subnet_ids
  kubernetes_version        = "1.36"
  endpoint_public_access    = true
  endpoint_private_access   = true
  public_access_cidrs       = ["10.0.0.0/8"]
  enabled_cluster_log_types = ["api", "audit", "authenticator"]
  enable_secrets_encryption = true
  enable_oidc               = true
  log_retention_days        = 14
}
```

### Access Control

```hcl
module "eks_cluster" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-cluster?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  subnet_ids         = module.vpc.private_subnet_ids
  kubernetes_version = "1.36"
  support_type       = "STANDARD"

  authentication_mode                         = "API"
  bootstrap_cluster_creator_admin_permissions = false

  access_entries = {
    platform = {
      principal_arn = "arn:aws:iam::123456789012:role/platform"
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          cluster_wide = true
        }
      }
    }
    developers = {
      principal_arn = "arn:aws:iam::123456789012:role/developers"
      policy_associations = {
        view = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"
          namespaces = ["myapp"]
        }
      }
    }
  }
}
```

> **Existing clusters:** set the authentication options when you create the cluster. Changing them later can make Terraform plan a cluster replacement, so read the plan before you apply. With `bootstrap_cluster_creator_admin_permissions = false`, add at least one administrator to `access_entries`, or nobody will be able to manage the cluster. If you keep the creator as administrator, do not list that same identity in `access_entries`: AWS already creates its entry.

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Enabled | No (disabled) | Yes | Yes | Yes |
| Public Endpoint | - | Yes | Yes | No |
| Private Endpoint | - | Yes | Yes | Yes |
| Log Types | - | api, audit | All 5 | All 5 |
| Secrets Encryption | - | No | Yes | Yes |
| OIDC Provider | - | Yes | Yes | Yes |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
| tls | >= 4.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| access_entries | Map of IAM principals allowed into the cluster. Each policy needs either namespaces or cluster_wide = true. Requires authentication_mode API or API_AND_CONFIG_MAP | <pre>map(object({<br/>    principal_arn     = string<br/>    type              = optional(string, "STANDARD")<br/>    kubernetes_groups = optional(list(string))<br/>    policy_associations = optional(map(object({<br/>      policy_arn   = string<br/>      namespaces   = optional(list(string), [])<br/>      cluster_wide = optional(bool, false)<br/>    })), {})<br/>  }))</pre> | `{}` | no |
| authentication_mode | Cluster authentication mode: API, API_AND_CONFIG_MAP or CONFIG_MAP. When null, the setting is not managed | `string` | `null` | no |
| bootstrap_cluster_creator_admin_permissions | Whether the identity that creates the cluster becomes its administrator. Only applies at creation and requires authentication_mode | `bool` | `null` | no |
| enable_oidc | Whether to create an OIDC provider for IRSA (overrides tier default) | `bool` | `null` | no |
| enable_secrets_encryption | Whether to enable envelope encryption for Kubernetes secrets (overrides tier default) | `bool` | `null` | no |
| enabled | Whether to create the EKS cluster (overrides tier default) | `bool` | `null` | no |
| enabled_cluster_log_types | List of EKS control plane log types to enable (overrides tier default) | `list(string)` | `null` | no |
| endpoint_private_access | Whether the EKS API server endpoint is accessible from within the VPC (overrides tier default) | `bool` | `null` | no |
| endpoint_public_access | Whether the EKS API server endpoint is publicly accessible (overrides tier default) | `bool` | `null` | no |
| kms_key_arn | ARN of the KMS key for secrets encryption (auto-created if null and encryption enabled) | `string` | `null` | no |
| kubernetes_version | Kubernetes version for the EKS cluster | `string` | `"1.36"` | no |
| log_retention_days | CloudWatch log group retention in days for EKS control plane logs | `number` | `30` | no |
| public_access_cidrs | List of CIDR blocks that can access the EKS public API server endpoint. Required when the public endpoint is on: use ["0.0.0.0/0"] to open it to the internet on purpose | `list(string)` | `null` | no |
| security_group_ids | Additional security group IDs for the EKS cluster | `list(string)` | `[]` | no |
| subnet_ids | List of subnet IDs for the EKS cluster (required when enabled) | `list(string)` | `[]` | no |
| support_type | Kubernetes version support policy: STANDARD (upgraded when standard support ends) or EXTENDED (kept, at extra cost). STANDARD needs a kubernetes_version still in standard support. When null, the setting is not managed | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | EKS cluster ARN |
| certificate_authority | Base64 encoded certificate authority data for the cluster |
| cluster_security_group_id | EKS cluster-managed security group ID |
| config | Resolved configuration for this EKS cluster |
| endpoint | EKS cluster API server endpoint |
| id | EKS cluster ID |
| name | EKS cluster name |
| oidc_provider_arn | ARN of the OIDC provider for IRSA |
| oidc_provider_url | OIDC issuer URL without the https:// prefix |
<!-- END_TF_DOCS -->
