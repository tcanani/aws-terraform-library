# Serverless Tier

Deploys a serverless API stack with a Lambda function, API Gateway, and DynamoDB table. Ideal for building REST APIs and event-driven applications without managing servers.

## What's Included

- Lambda function (Python 3.12) with configurable environment variables
- API Gateway (HTTP API) with routes for CRUD operations (`GET /items`, `POST /items`, `GET /items/{id}`)
- DynamoDB table with hash key and range key
- IAM roles and policies for Lambda execution
- Optional VPC attachment and container-based Lambda support

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- A Lambda deployment package (`lambda.zip`) in the working directory

## Usage

```bash
# Create your Lambda deployment package first
zip lambda.zip index.py

terraform init
terraform plan
terraform apply
```

## Tier

Standard (default). Supports starter, standard, and enterprise tiers.

## Estimated Cost

~$1-20/month (pay-per-use pricing; varies heavily by request volume and DynamoDB capacity)
