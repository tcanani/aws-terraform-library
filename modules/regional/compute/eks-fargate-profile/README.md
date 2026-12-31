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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-fargate-profile?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-fargate-profile?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-fargate-profile?ref=main"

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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster_name | EKS cluster name | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| subnet_ids | List of private subnet IDs for Fargate pods | `list(string)` | n/a | yes |
| enabled | Whether to create the Fargate profile (overrides tier default) | `bool` | `null` | no |
| profile_name | Name for the Fargate profile (auto-generated if null) | `string` | `null` | no |
| selectors | Pod selectors for the Fargate profile | <pre>list(object({<br/>    namespace = string<br/>    labels    = optional(map(string))<br/>  }))</pre> | <pre>[<br/>  {<br/>    "labels": null,<br/>    "namespace": "default"<br/>  }<br/>]</pre> | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | EKS Fargate profile ARN |
| config | Resolved configuration for this EKS Fargate profile |
| id | EKS Fargate profile ID |
| name | EKS Fargate profile name |
| role_arn | IAM role ARN for the Fargate pod execution role |
<!-- END_TF_DOCS -->
