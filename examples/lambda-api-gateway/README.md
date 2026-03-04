# Lambda with API Gateway

Deploys a Lambda function behind an HTTP API Gateway with a GET /hello route, CORS configuration, and API Gateway permission to invoke the function.

## What's Included

- Lambda function (Python 3.12 runtime)
- HTTP API Gateway with auto-deploy stage
- GET /hello route with Lambda proxy integration
- CORS configuration (allow all origins)

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- A `lambda.zip` deployment package in the working directory

## Usage

```bash
terraform init
terraform plan
terraform apply
```

After deploy, access the API at the `hello_url` output.

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

Minimal -- Lambda and API Gateway are pay-per-request. Effectively free at low traffic volumes.
