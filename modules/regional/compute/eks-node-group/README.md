# EKS Node Group Module

Creates an EKS managed node group with IAM roles, launch template, and configurable scaling. Supports tier-based defaults for instance types, scaling, and disk sizing.

## Features

- Managed EKS node group with auto-scaling
- Automatic IAM role creation with required policies
- Launch template with encrypted EBS volumes
- Support for ON_DEMAND and SPOT capacity types
- Kubernetes labels and taints
- Optional SSH access with security group restrictions
- Configurable update strategy
- Optional IMDSv2 enforcement

## Usage

### Basic (with tier)

```hcl
module "eks_node_group" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-node-group?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  cluster_name = module.eks.name
  subnet_ids   = module.vpc.config.private_subnet_ids
}
```

### Custom Configuration

```hcl
module "eks_node_group" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-node-group?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  cluster_name   = module.eks.name
  subnet_ids     = module.vpc.config.private_subnet_ids
  instance_types = ["m5.2xlarge"]
  desired_size   = 5
  min_size       = 3
  max_size        = 15

  kubernetes_labels = {
    workload = "general"
  }

  kubernetes_taints = [
    {
      key    = "dedicated"
      value  = "gpu"
      effect = "NO_SCHEDULE"
    }
  ]
}
```

### With SSH Access

```hcl
module "eks_node_group" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-node-group?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  cluster_name = module.eks.name
  subnet_ids   = module.vpc.config.private_subnet_ids

  ssh_key_name              = "my-key-pair"
  source_security_group_ids = [module.bastion_sg.id]
}
```

### IMDSv2 Only

```hcl
module "eks_node_group" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-node-group?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  cluster_name = module.eks.name
  subnet_ids   = module.vpc.private_subnet_ids

  require_imdsv2 = true
}
```

Metadata responses travel one network hop by default, so pods cannot use the node's IAM role. Pods on the host network still can. Set `imds_hop_limit = 2` only for workloads that need instance metadata. Turning this on replaces the running nodes.

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|------|---------|----------|------------|
| Instance Types | t3.medium | t3.medium | t3.large, m5.large | m5.xlarge, c5.xlarge |
| Desired Size | 1 | 2 | 2 | 3 |
| Min Size | 1 | 1 | 2 | 3 |
| Max Size | 2 | 3 | 6 | 10 |
| Disk Size (GB) | 20 | 20 | 50 | 100 |
| Capacity Type | ON_DEMAND | ON_DEMAND | ON_DEMAND | ON_DEMAND |
| AMI Type | AL2023_x86_64_STANDARD | AL2023_x86_64_STANDARD | AL2023_x86_64_STANDARD | AL2023_x86_64_STANDARD |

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
| subnet_ids | List of subnet IDs for the node group | `list(string)` | n/a | yes |
| ami_type | AMI type for the nodes (overrides tier default) | `string` | `null` | no |
| capacity_type | Capacity type for nodes: ON_DEMAND or SPOT (overrides tier default) | `string` | `null` | no |
| desired_size | Desired number of nodes (overrides tier default) | `number` | `null` | no |
| disk_size | Disk size in GB for each node (overrides tier default) | `number` | `null` | no |
| imds_hop_limit | Network hops allowed for instance metadata responses. The default of 1 keeps pods away from the node credentials. Requires require_imdsv2 | `number` | `null` | no |
| instance_types | List of EC2 instance types for the node group (overrides tier default) | `list(string)` | `null` | no |
| kubernetes_labels | Labels applied to Kubernetes nodes | `map(string)` | `{}` | no |
| kubernetes_taints | Taints applied to Kubernetes nodes | <pre>list(object({<br/>    key    = string<br/>    value  = string<br/>    effect = string<br/>  }))</pre> | `[]` | no |
| max_size | Maximum number of nodes (overrides tier default) | `number` | `null` | no |
| max_unavailable | Maximum number of unavailable nodes during update | `number` | `1` | no |
| min_size | Minimum number of nodes (overrides tier default) | `number` | `null` | no |
| node_group_name | Name for the node group (auto-generated if null) | `string` | `null` | no |
| require_imdsv2 | Whether to refuse IMDSv1 on the nodes. Changing it replaces running nodes | `bool` | `false` | no |
| source_security_group_ids | Security group IDs allowed SSH access to nodes | `list(string)` | `[]` | no |
| ssh_key_name | EC2 key pair name for SSH access to nodes (optional) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | EKS node group ARN |
| config | Resolved configuration for this EKS node group |
| id | EKS node group ID |
| name | EKS node group name |
| role_arn | IAM role ARN for the node group |
| status | EKS node group status |
<!-- END_TF_DOCS -->
