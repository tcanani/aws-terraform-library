# Multi-Agent AI Platform

Deploys a full AI agent platform powered by Amazon Bedrock, combining authentication, serverless compute, vector search, and RAG (Retrieval-Augmented Generation) capabilities.

## What's Included

- KMS encryption key for sensitive resources
- Cognito user pool and app client (OAuth 2.0 authentication)
- Lambda function (Python 3.13) for agent logic
- API Gateway HTTP API with routes: /chat, /agents, /sessions
- DynamoDB table for session state
- S3 bucket for document storage
- Bedrock Knowledge Base (RAG with documents in S3 and vectors in S3 Vectors)
- SSM Parameters for configuration (API endpoint, Cognito pool ID)
- CloudWatch observability

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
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

Mostly pay per use: Bedrock, Lambda, DynamoDB, S3 and S3 Vectors. Nothing here runs by the hour. Use the [AWS Pricing Calculator](https://calculator.aws/) with your volumes.
