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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/eks-pod-identity?ref=main"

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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster_arn | ARN of the EKS cluster. The role trusts only this cluster | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| service_account_name | Kubernetes ServiceAccount that receives the role | `string` | n/a | yes |
| service_account_namespace | Kubernetes namespace of the ServiceAccount | `string` | n/a | yes |
| inline_policies | Map of inline policy names to JSON policy documents | `map(string)` | `{}` | no |
| managed_policy_arns | List of managed IAM policy ARNs to attach to the role | `list(string)` | `[]` | no |
| permissions_boundary_arn | ARN of the permissions boundary policy to attach to the role | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | IAM role ARN |
| association_id | Pod Identity association ID |
| config | Resolved configuration for this Pod Identity role |
| id | IAM role ID |
| name | IAM role name |
<!-- END_TF_DOCS -->
