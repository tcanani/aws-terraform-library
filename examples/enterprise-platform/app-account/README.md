# Enterprise Platform - Application Account

Step 3 of 3. Creates the platform where the applications run. See the [overview](../).

## What's Included

- VPC with NAT gateways, VPC endpoints and a Transit Gateway attachment
- EKS cluster with a node group and add-ons, and an IAM role for a service account
- ECR repositories
- Aurora clusters, with credentials in Secrets Manager
- ElastiCache Redis
- SQS queues, standard and FIFO, and an SNS topic for alerts
- S3 buckets for logs and assets
- Backup plan that copies to the shared services account
- CloudWatch logs and alarms, and Route 53 zones
- KMS keys and account baseline

## Prerequisites

- Terraform >= 1.14.0
- [master-account](../master-account/) and [shared-account](../shared-account/) deployed
- Credentials of the application account

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Inputs

| Name | Description | Required |
|------|-------------|:--------:|
| `transit_gateway_id` | Transit Gateway of the shared services account | yes |
| `backup_destination_vault_arn` | Central backup vault | yes |
| `shared_backup_kms_key_arn` | KMS key of the central backup vault | yes |
| `domain_name` | Main domain (default `example.com`) | no |
| `certificate_arn` | ACM certificate for HTTPS | no |
| `aws_region` | AWS region (default `us-east-1`) | no |
| `name` | Project name (default `enterprise`) | no |
| `environment` | Environment (default `production`) | no |

## Next Step

Run `terraform output summary` for the addresses of what was created.
