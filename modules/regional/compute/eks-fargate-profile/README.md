# EKS Fargate Profile Module

Creates an EKS Fargate profile with IAM execution role and configurable pod selectors. Supports tier-based enablement -- disabled by default for basic/starter/standard tiers, enabled for enterprise.

## Features

- Fargate pod execution IAM role with required policies
- Configurable pod selectors (namespace and labels)
- Tier-controlled enablement (disabled by default, enterprise-enabled)
- Conditional resource creation via `enabled` flag
- Auto-generated profile name

## Usage

### Basic (enterprise tier)

```hcl
module "eks_fargate" {
  source = "../../modules/regional/compute/eks-fargate-profile"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  cluster_name = module.eks.name
  subnet_ids   = module.vpc.config.private_subnet_ids
}
```

### With Custom Selectors

```hcl
module "eks_fargate" {
  source = "../../modules/regional/compute/eks-fargate-profile"

  name        = "myapp"
  environment = "production"
  enabled     = true

  cluster_name = module.eks.name
  subnet_ids   = module.vpc.config.private_subnet_ids

  selectors = [
    {
      namespace = "kube-system"
      labels    = { "k8s-app" = "kube-dns" }
    },
    {
      namespace = "fargate-workloads"
    }
  ]
}
```

### Explicitly Disabled

```hcl
module "eks_fargate" {
  source = "../../modules/regional/compute/eks-fargate-profile"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  cluster_name = module.eks.name
  subnet_ids   = module.vpc.config.private_subnet_ids
  # Fargate is disabled by default for starter tier
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Enabled | No | No | No | Yes |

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
| cluster_name | EKS cluster name | `string` | n/a | yes |
| subnet_ids | Private subnet IDs | `list(string)` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| enabled | Enable Fargate profile | `bool` | tier default | no |
| profile_name | Fargate profile name | `string` | auto | no |
| selectors | Pod selectors | `list(object)` | `[{namespace="default"}]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Fargate profile ID (empty string if disabled) |
| arn | Fargate profile ARN (empty string if disabled) |
| name | Fargate profile name (empty string if disabled) |
| role_arn | Fargate execution role ARN (empty string if disabled) |
| config | Resolved configuration (enabled, profile_name, selectors, role_arn) |
