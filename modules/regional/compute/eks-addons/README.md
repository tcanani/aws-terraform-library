# EKS Addons Module

Manages EKS cluster addons (vpc-cni, coredns, kube-proxy, aws-ebs-csi-driver) with tier-based defaults. The basic tier installs no addons (EKS disabled), while starter includes the three core addons, and standard/enterprise add the EBS CSI driver.

## Features

- Declarative addon management via `for_each`
- Tier-based addon selection
- Per-addon version pinning
- IRSA (IAM Roles for Service Accounts) support
- Custom configuration values per addon
- Conflict resolution on create and update
- Optional network policy enforcement and Pod Identity agent

## Usage

### Basic (with tier)

```hcl
module "eks_addons" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-addons?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  cluster_name = module.eks.name
}
```

### Custom Addons

```hcl
module "eks_addons" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-addons?ref=main"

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

### Network Policies and Pod Identity

```hcl
module "eks_addons" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-addons?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  cluster_name = module.eks.name

  enable_network_policy     = true
  enable_pod_identity_agent = true
}
```

`enable_network_policy` makes the VPC CNI enforce `NetworkPolicy` objects and keeps any other `configuration_values` you set for it. It does not block traffic on its own: add a default-deny policy to each namespace.

Both options cover Linux nodes on EC2 only. On Fargate, [network policies](https://docs.aws.amazon.com/eks/latest/userguide/cni-network-policy.html) are not enforced and [Pod Identity](https://docs.aws.amazon.com/eks/latest/userguide/pod-identities.html) does not work.

### Basic Tier (no addons — EKS disabled)

```hcl
module "eks_addons" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-addons?ref=main"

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
| addons | Map of EKS addons to install. When null, uses tier defaults. Keys are addon names. | <pre>map(object({<br/>    resolve_conflicts_on_create = optional(string, "OVERWRITE")<br/>    resolve_conflicts_on_update = optional(string, "OVERWRITE")<br/>    addon_version               = optional(string)<br/>    service_account_role_arn    = optional(string)<br/>    configuration_values        = optional(string)<br/>  }))</pre> | `null` | no |
| enable_network_policy | Whether the VPC CNI enforces Kubernetes network policies. Requires the vpc-cni addon | `bool` | `false` | no |
| enable_pod_identity_agent | Whether to install the EKS Pod Identity agent along with the other addons | `bool` | `false` | no |
| kubernetes_version | Kubernetes version for addon compatibility | `string` | `null` | no |
| service_account_role_arns | Map of addon names to IAM role ARNs. Unlike addons, it also works with the tier addons. A role set in addons wins | `map(string)` | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Map of addon names to addon ARNs |
| config | Resolved configuration for EKS addons |
| id | Map of addon names to addon IDs |
| name | Comma-separated list of installed addon names |
<!-- END_TF_DOCS -->
