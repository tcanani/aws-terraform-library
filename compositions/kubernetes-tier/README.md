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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/kubernetes-tier?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/kubernetes-tier?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/kubernetes-tier?ref=main"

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
| subnet_ids | Subnets for EKS cluster and node groups | `list(string)` | n/a | yes |
| vpc_id | VPC ID for endpoints | `string` | n/a | yes |
| access_entries | Map of IAM principals allowed into the cluster. Each policy needs either namespaces or cluster_wide = true. Requires authentication_mode API or API_AND_CONFIG_MAP | <pre>map(object({<br/>    principal_arn     = string<br/>    type              = optional(string, "STANDARD")<br/>    kubernetes_groups = optional(list(string))<br/>    policy_associations = optional(map(object({<br/>      policy_arn   = string<br/>      namespaces   = optional(list(string), [])<br/>      cluster_wide = optional(bool, false)<br/>    })), {})<br/>  }))</pre> | `{}` | no |
| addons | Map of EKS addons to install (overrides tier default) | <pre>map(object({<br/>    resolve_conflicts_on_create = optional(string, "OVERWRITE")<br/>    resolve_conflicts_on_update = optional(string, "OVERWRITE")<br/>    addon_version               = optional(string)<br/>    service_account_role_arn    = optional(string)<br/>    configuration_values        = optional(string)<br/>  }))</pre> | `null` | no |
| authentication_mode | Cluster authentication mode: API, API_AND_CONFIG_MAP or CONFIG_MAP. When null, the setting is not managed | `string` | `null` | no |
| bootstrap_cluster_creator_admin_permissions | Whether the identity that creates the cluster becomes its administrator. Only applies at creation and requires authentication_mode | `bool` | `null` | no |
| ebs_csi_irsa | Create IRSA role for the ebs-csi-driver addon | `bool` | `true` | no |
| enable_addons | Whether to install EKS addons (overrides tier default) | `bool` | `null` | no |
| enable_fargate | Whether to create a Fargate profile (overrides tier default) | `bool` | `null` | no |
| enable_network_policy | Whether the VPC CNI enforces Kubernetes network policies. Requires the vpc-cni addon | `bool` | `false` | no |
| enable_pod_identity_agent | Whether to install the EKS Pod Identity agent, plus its VPC endpoint when endpoints are enabled | `bool` | `false` | no |
| enable_vpc_endpoints | Create VPC endpoints for EKS in private subnets (overrides tier default) | `bool` | `null` | no |
| enabled | Whether to create any resources (overrides tier default) | `bool` | `null` | no |
| endpoint_private_access | Whether the EKS API server endpoint is accessible from within the VPC (overrides tier default) | `bool` | `null` | no |
| endpoint_public_access | Whether the EKS API server endpoint is publicly accessible (overrides tier default) | `bool` | `null` | no |
| endpoint_subnet_ids | Subnet IDs for VPC endpoints (defaults to subnet_ids if not provided) | `list(string)` | `null` | no |
| fargate_selectors | Pod selectors for the Fargate profile | <pre>list(object({<br/>    namespace = string<br/>    labels    = optional(map(string))<br/>  }))</pre> | <pre>[<br/>  {<br/>    "labels": null,<br/>    "namespace": "kube-system"<br/>  }<br/>]</pre> | no |
| imds_hop_limit | Network hops allowed for instance metadata responses (defaults to 1). Requires require_imdsv2 | `number` | `null` | no |
| kubernetes_version | Kubernetes version for the EKS cluster | `string` | `"1.36"` | no |
| node_group_count | Number of node groups to create (overrides tier default) | `number` | `null` | no |
| public_access_cidrs | List of CIDR blocks that can access the EKS public API server endpoint. Required when the public endpoint is on: use ["0.0.0.0/0"] to open it to the internet on purpose | `list(string)` | `null` | no |
| require_imdsv2 | Whether to refuse IMDSv1 on the nodes. Changing it replaces running nodes | `bool` | `false` | no |
| route_table_ids | Route tables of the private subnets. Without them, S3 traffic does not use the gateway endpoint | `list(string)` | `[]` | no |
| security_group_ids | Additional security group IDs for the EKS cluster | `list(string)` | `[]` | no |
| support_type | Kubernetes version support policy: STANDARD (upgraded when standard support ends) or EXTENDED (kept, at extra cost). STANDARD needs a kubernetes_version still in standard support. When null, the setting is not managed | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_arn | EKS cluster ARN |
| cluster_certificate_authority | Base64 encoded certificate authority data for the cluster |
| cluster_endpoint | EKS cluster API server endpoint |
| cluster_id | EKS cluster ID |
| cluster_name | EKS cluster name |
| config | Resolved configuration for this kubernetes tier |
| fargate_profile_arn | EKS Fargate profile ARN |
| node_group_arn | EKS node group ARN |
| node_group_name | EKS node group name |
| oidc_provider_arn | ARN of the OIDC provider for IRSA |
| vpc_endpoint_ids | VPC endpoint configuration |
<!-- END_TF_DOCS -->
