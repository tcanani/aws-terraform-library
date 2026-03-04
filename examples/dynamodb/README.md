# DynamoDB

Deploys a DynamoDB table with provisioned capacity, autoscaling, a Global Secondary Index, point-in-time recovery, and TTL. Demonstrates a production-ready NoSQL table configuration.

## What's Included

- DynamoDB table with composite primary key (PK + SK)
- Provisioned billing mode with read/write autoscaling (5-100 RCU, 5-50 WCU)
- Global Secondary Index (GSI1)
- Point-in-time recovery (PITR) enabled
- TTL on `ExpiresAt` attribute
- Server-side encryption

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$5-30/month (provisioned capacity with autoscaling, varies by read/write throughput)
