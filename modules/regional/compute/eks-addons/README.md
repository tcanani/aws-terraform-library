# EKS Addons Module

Manages EKS cluster addons (vpc-cni, coredns, kube-proxy, aws-ebs-csi-driver) with tier-based defaults. The basic tier installs no addons (EKS disabled), while starter includes the three core addons, and standard/enterprise add the EBS CSI driver.

## Features

- Declarative addon management via `for_each`
- Tier-based addon selection
- Per-addon version pinning
- IRSA (IAM Roles for Service Accounts) support
- Custom configuration values per addon
- Conflict resolution on create and update

## Usage

### Basic (with tier)

```hcl
module "eks_addons" {
  source = "../../modules/regional/compute/eks-addons"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  cluster_name = module.eks.name
}
```

### Custom Addons

```hcl
module "eks_addons" {
  source = "../../modules/regional/compute/eks-addons"

  name        = "myapp"
  environment = "production"

  cluster_name = module.eks.name

  addons = {
    vpc-cni = {
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "OVERWRITE"
    }
    coredns = {
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "OVERWRITE"
      addon_version               = "v1.11.1-eksbuild.4"
    }
    kube-proxy = {
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "OVERWRITE"
    }
    aws-ebs-csi-driver = {
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "OVERWRITE"
      service_account_role_arn    = module.ebs_csi_irsa.arn
    }
  }
}
```

### Basic Tier (no addons — EKS disabled)

```hcl
module "eks_addons" {
  source = "../../modules/regional/compute/eks-addons"

  name        = "myapp"
  environment = "dev"
  tier        = "basic"

  cluster_name = module.eks.name
  # No addons will be installed (EKS is disabled for basic tier)
}
```

## Tier Defaults

| Addon | Basic | Starter | Standard | Enterprise |
|-------|-------|---------|----------|------------|
| vpc-cni | - | Yes | Yes | Yes |
| coredns | - | Yes | Yes | Yes |
| kube-proxy | - | Yes | Yes | Yes |
| aws-ebs-csi-driver | - | - | Yes | Yes |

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
| tier | Preset tier | `string` | `null` | no |
| addons | Map of addons to install | `map(object)` | tier default | no |
| kubernetes_version | Kubernetes version | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Map of addon names to IDs |
| arn | Map of addon names to ARNs |
| name | Comma-separated list of addon names |
| config | Resolved configuration (cluster_name, addon_count, addon_names, kubernetes_version) |
