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
  source = "../../modules/regional/compute/eks-cluster"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  subnet_ids = module.vpc.private_subnet_ids
}
```

### Enterprise (private endpoint only)

```hcl
module "eks_cluster" {
  source = "../../modules/regional/compute/eks-cluster"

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
  source = "../../modules/regional/compute/eks-cluster"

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
  source = "../../modules/regional/compute/eks-cluster"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
| tls | >= 4.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| enabled | Create the cluster | `bool` | tier default | no |
| kubernetes_version | EKS Kubernetes version | `string` | `"1.36"` | no |
| subnet_ids | Subnet IDs for the cluster | `list(string)` | `[]` | when enabled |
| security_group_ids | Additional security groups | `list(string)` | `[]` | no |
| endpoint_public_access | Enable public API endpoint | `bool` | tier default | no |
| endpoint_private_access | Enable private API endpoint | `bool` | tier default | no |
| public_access_cidrs | Networks that can reach the public endpoint | `list(string)` | `null` | when the public endpoint is on |
| enabled_cluster_log_types | Control plane log types | `list(string)` | tier default | no |
| enable_secrets_encryption | Enable secrets encryption | `bool` | tier default | no |
| kms_key_arn | KMS key ARN for encryption | `string` | auto-created | no |
| enable_oidc | Create OIDC provider for IRSA | `bool` | tier default | no |
| support_type | Version support policy: `STANDARD` or `EXTENDED` | `string` | not managed | no |
| authentication_mode | `API`, `API_AND_CONFIG_MAP` or `CONFIG_MAP` | `string` | not managed | no |
| bootstrap_cluster_creator_admin_permissions | Make the cluster creator an administrator. Requires `authentication_mode` | `bool` | not managed | no |
| access_entries | IAM principals allowed into the cluster. Requires an API authentication mode | `map(object)` | `{}` | no |
| log_retention_days | CloudWatch log retention | `number` | `30` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | EKS cluster ID |
| arn | EKS cluster ARN |
| name | EKS cluster name |
| endpoint | EKS API server endpoint |
| certificate_authority | Base64 encoded CA certificate |
| cluster_security_group_id | Cluster-managed security group ID |
| oidc_provider_arn | OIDC provider ARN for IRSA |
| oidc_provider_url | OIDC issuer URL (without https://) |
| config | Resolved configuration |
