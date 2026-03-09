# Kubernetes Tier Composition

Terraform composition that combines EKS Cluster, Node Group, Fargate Profile, IRSA, Addons, and VPC Endpoints into a turnkey Kubernetes deployment on AWS.

## What's Included

- **EKS Cluster** with OIDC provider for IRSA
- **Node Group** for EC2-based workloads
- **Fargate Profile** for serverless pods (enterprise tier)
- **IRSA** role for ebs-csi-driver addon
- **EKS Addons** (vpc-cni, coredns, kube-proxy, ebs-csi-driver)
- **VPC Endpoints** for private cluster communication (standard+ tiers)

## Usage

### Starter Tier

```hcl
module "kubernetes" {
  source = "path/to/compositions/kubernetes-tier"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"  # Cluster + node group + addons, no VPC endpoints

  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.private_subnet_ids
}
```

### Standard Tier

```hcl
module "kubernetes" {
  source = "path/to/compositions/kubernetes-tier"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"  # Cluster + node group + addons + VPC endpoints

  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.private_subnet_ids

  kubernetes_version = "1.32"
}
```

### Enterprise Tier

```hcl
module "kubernetes" {
  source = "path/to/compositions/kubernetes-tier"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"  # Full: cluster + node group + Fargate + addons + VPC endpoints

  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.private_subnet_ids

  fargate_selectors = [
    { namespace = "kube-system", labels = null },
    { namespace = "batch-jobs", labels = { workload = "fargate" } },
  ]
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|------|---------|----------|------------|
| Enabled | No | Yes | Yes | Yes |
| Node Groups | 0 | 1 | 1 | 1 |
| Fargate | No | No | No | Yes |
| Addons | No | Yes | Yes | Yes |
| VPC Endpoints | No | No | Yes | Yes |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
