# EKS Secure

An EKS cluster with the security options of the `kubernetes-tier` composition turned on. It uses relative sources, so it runs from a clone of this repository, without access to the private registry.

## What's Turned On

- Kubernetes 1.36 on standard support
- API endpoint limited to the networks you list
- Access by IAM access entries only, with one named administrator
- IMDSv2 required on the nodes, out of reach for pods outside the host network
- Network policy enforcement in the VPC CNI
- Pod Identity agent, with a role that a single ServiceAccount can use

## Usage

```bash
terraform init
terraform apply \
  -var 'admin_role_arn=arn:aws:iam::123456789012:role/platform' \
  -var 'admin_cidrs=["203.0.113.0/24"]'

# When you are done:
terraform destroy
```

`admin_role_arn` must be a role you can assume, or you will not be able to use the cluster.

This creates billable resources: the EKS control plane, two nodes and a NAT gateway.
