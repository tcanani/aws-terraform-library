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

  kubernetes_version = "1.36"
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

## Security Options

All of them are off by default, so existing clusters do not change. A runnable setup is in [`examples/eks-secure`](../../examples/eks-secure).

| Input | Description | Default |
|-------|-------------|---------|
| `endpoint_public_access`, `endpoint_private_access` | Where the API server can be reached from | tier default |
| `public_access_cidrs` | Networks allowed to reach the public endpoint | none: required when the public endpoint is on |
| `support_type` | `STANDARD` or `EXTENDED` version support | not managed |
| `authentication_mode`, `bootstrap_cluster_creator_admin_permissions`, `access_entries` | Who can enter the cluster. Best set at creation: see the [cluster module](../../modules/regional/compute/eks-cluster) | not managed |
| `require_imdsv2`, `imds_hop_limit` | Refuse IMDSv1 and keep pods away from the node role. Replaces nodes | `false`, `1` |
| `enable_network_policy` | Enforce Kubernetes network policies | `false` |
| `enable_pod_identity_agent` | Install the Pod Identity agent and, with VPC endpoints on, the `eks-auth` endpoint | `false` |

- **Fargate:** pods that match `fargate_selectors` get neither network policies nor Pod Identity. This matters in the enterprise tier, which creates a Fargate profile.
- **Public endpoint:** `public_access_cidrs` is required, so nobody opens the API to the internet by accident. The nodes use the private endpoint, which is on in every tier.

## Storage and S3 Traffic

- **EBS CSI driver:** where the driver is installed (standard and enterprise tiers, or listed in `addons`), it uses the IAM role created here. Set `ebs_csi_irsa = false` to bring your own role through `addons`, or in the starter tier, which does not install the driver.
- **If you already gave the driver another identity** (Pod Identity, a ServiceAccount annotation or the node role), check it before you upgrade: the role created here takes over. It has only `AmazonEBSCSIDriverPolicy`, so volumes encrypted with your own KMS key need extra permissions.
- **S3 endpoint:** in the tiers with VPC endpoints, pass `route_table_ids = module.network.private_route_table_ids` so that S3 traffic from the private subnets uses the gateway endpoint instead of the NAT gateway. On a running cluster this interrupts open S3 connections, and bucket policies that allow the NAT address stop matching.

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
