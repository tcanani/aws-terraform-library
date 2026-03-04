# Data Tier

Deploys an Aurora PostgreSQL database cluster and ElastiCache Redis with secrets management using the data-tier composition.

## What's Included

- Aurora PostgreSQL cluster with configurable instance class and count
- ElastiCache Redis cluster
- Secrets Manager entries for database and cache credentials
- DB subnet group and cache subnet group

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- An existing VPC with data subnets and a database security group

## Usage

```bash
terraform init
terraform plan -var="vpc_id=vpc-xxx" \
               -var='data_subnet_ids=["subnet-aaa","subnet-bbb"]' \
               -var="database_security_group_id=sg-xxx"
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$200-500/month (Aurora db.r6g.large ~$200/month + ElastiCache cache.r6g.large ~$150/month, varies by tier)
