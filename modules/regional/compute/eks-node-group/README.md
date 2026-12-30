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
  source = "../../modules/regional/compute/eks-node-group"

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
  source = "../../modules/regional/compute/eks-node-group"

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
  source = "../../modules/regional/compute/eks-node-group"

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
  source = "../../modules/regional/compute/eks-node-group"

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
| subnet_ids | Subnet IDs for nodes | `list(string)` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| node_group_name | Node group name | `string` | auto | no |
| instance_types | EC2 instance types | `list(string)` | tier default | no |
| desired_size | Desired node count | `number` | tier default | no |
| min_size | Minimum node count | `number` | tier default | no |
| max_size | Maximum node count | `number` | tier default | no |
| disk_size | Disk size in GB | `number` | tier default | no |
| capacity_type | ON_DEMAND or SPOT | `string` | tier default | no |
| ami_type | AMI type | `string` | tier default | no |
| kubernetes_labels | Node labels | `map(string)` | `{}` | no |
| kubernetes_taints | Node taints | `list(object)` | `[]` | no |
| ssh_key_name | EC2 key pair name | `string` | `null` | no |
| source_security_group_ids | SGs for SSH access | `list(string)` | `[]` | no |
| require_imdsv2 | Refuse IMDSv1 on the nodes | `bool` | `false` | no |
| imds_hop_limit | Metadata response hop limit. Requires `require_imdsv2` | `number` | `1` | no |
| max_unavailable | Max unavailable during update | `number` | `1` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | EKS node group ID |
| arn | EKS node group ARN |
| name | EKS node group name |
| role_arn | IAM role ARN |
| status | Node group status |
| config | Resolved configuration (instance_types, scaling, disk_size, capacity_type, ami_type, role_arn) |
