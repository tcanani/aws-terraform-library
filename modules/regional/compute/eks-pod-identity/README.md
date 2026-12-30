# EKS Pod Identity Module

Creates an IAM role for a single Kubernetes ServiceAccount and binds it with EKS Pod Identity.

## Features

- Role trusted only by the EKS Pod Identity service
- Trust limited to one cluster, one namespace and one ServiceAccount
- No permissions by default: the caller adds managed or inline policies
- Optional permissions boundary
- No OIDC provider needed, unlike IRSA

## Usage

```hcl
module "orders_identity" {
  source = "../../modules/regional/compute/eks-pod-identity"

  name        = "myapp"
  environment = "production"

  cluster_arn               = module.eks_cluster.arn
  service_account_namespace = "orders"
  service_account_name      = "orders-api"

  inline_policies = {
    read-queue = data.aws_iam_policy_document.read_queue.json
  }
}
```

The cluster needs the Pod Identity agent (`enable_pod_identity_agent` in the [addons module](../eks-addons)), and the ServiceAccount must exist in the cluster. Pods get the role when they start, so restart the ones already running. Pod Identity [does not work on Fargate](https://docs.aws.amazon.com/eks/latest/userguide/pod-identities.html): use IRSA there.

The role name is shortened to fit the IAM limit and ends with a hash, so read it from the `name` output.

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
| cluster_arn | EKS cluster ARN | `string` | n/a | yes |
| service_account_namespace | ServiceAccount namespace | `string` | n/a | yes |
| service_account_name | ServiceAccount name | `string` | n/a | yes |
| tier | Preset tier, used only for tags | `string` | `null` | no |
| managed_policy_arns | Managed policies to attach | `list(string)` | `[]` | no |
| inline_policies | Inline policies (name = JSON) | `map(string)` | `{}` | no |
| permissions_boundary_arn | Permissions boundary | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | IAM role ID |
| arn | IAM role ARN |
| name | IAM role name |
| association_id | Pod Identity association ID |
| config | Resolved configuration |
