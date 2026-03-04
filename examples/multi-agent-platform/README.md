# Multi-Agent AI Platform

Deploys a full AI agent platform powered by Amazon Bedrock, combining authentication, serverless compute, vector search, and RAG (Retrieval-Augmented Generation) capabilities.

## What's Included

- KMS encryption key for sensitive resources
- Cognito user pool and app client (OAuth 2.0 authentication)
- Lambda function (Python 3.12) for agent logic
- API Gateway HTTP API with routes: /chat, /agents, /sessions
- DynamoDB table for session state
- S3 bucket for document storage
- OpenSearch Serverless collection (vector search)
- Bedrock Knowledge Base (RAG with S3 + OpenSearch)
- SSM Parameters for configuration (API endpoint, Cognito pool ID)
- CloudWatch observability

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- A `lambda.zip` deployment package in the working directory
- Amazon Bedrock model access enabled in your AWS account

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$200-400/month (OpenSearch Serverless OCUs, Bedrock usage, Lambda, DynamoDB, S3). Varies significantly by usage volume.
