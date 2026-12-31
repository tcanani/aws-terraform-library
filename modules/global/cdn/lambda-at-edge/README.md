# Lambda@Edge Module

Creates an AWS Lambda@Edge function for use with CloudFront distributions. Lambda@Edge functions run at AWS edge locations to customize content delivery.

## Features

- Automatic IAM role with dual trust policy (lambda + edgelambda)
- Event type constraint enforcement (viewer: 5s/128MB, origin: 30s/10240MB)
- Published versions (required for CloudFront association)
- CloudWatch log group with configurable retention
- Tier-based defaults for memory, timeout, and log retention

## Important Constraints

Lambda@Edge has specific limitations compared to regular Lambda:

- **Must be deployed in us-east-1** (CloudFront requirement)
- **No environment variables** (use SSM Parameter Store or hardcode)
- **No VPC configuration** (runs at edge locations)
- **No container images** (Zip packages only)
- **Viewer events**: max 5s timeout, max 128MB memory
- **Origin events**: max 30s timeout, max 10240MB memory

## Usage

### Security Headers (Viewer Response)

```hcl
module "security_headers" {
  source = "../../modules/global/cdn/lambda-at-edge"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  runtime    = "nodejs24.x"
  handler    = "index.handler"
  filename   = "security-headers.zip"
  event_type = "viewer-response"
}
```

### URL Rewriting (Origin Request)

```hcl
module "url_rewrite" {
  source = "../../modules/global/cdn/lambda-at-edge"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  runtime    = "python3.13"
  handler    = "index.handler"
  filename   = "url-rewrite.zip"
  event_type = "origin-request"
}
```

### With CloudFront Integration

```hcl
module "edge_function" {
  source = "../../modules/global/cdn/lambda-at-edge"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  runtime    = "nodejs24.x"
  handler    = "index.handler"
  filename   = "auth.zip"
  event_type = "viewer-request"
}

module "cloudfront" {
  source = "../../modules/global/cdn/cloudfront-alb"

  name            = "myapp"
  environment     = "production"
  tier            = "standard"
  alb_domain_name = "my-alb-123456.us-east-1.elb.amazonaws.com"

  lambda_function_associations = [
    {
      event_type   = "viewer-request"
      lambda_arn   = module.edge_function.qualified_arn
      include_body = false
    }
  ]
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Memory Size | 128 MB | 128 MB | 256 MB | 512 MB |
| Timeout | 5s | 5s | 15s | 30s |
| Log Retention | 1 day | 7 days | 30 days | 90 days |

> Note: Viewer events are automatically capped at 128MB/5s regardless of tier.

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
| tier | Preset tier | `string` | `null` | no |
| description | Function description | `string` | auto | no |
| runtime | Lambda runtime | `string` | n/a | yes |
| handler | Function entrypoint | `string` | n/a | yes |
| filename | Local .zip file path | `string` | `null` | no |
| source_code_hash | Base64 SHA-256 of the package | `string` | calculated from `filename` | no |
| s3_bucket | S3 bucket for package | `string` | `null` | no |
| s3_key | S3 key for package | `string` | `null` | no |
| s3_object_version | S3 object version | `string` | `null` | no |
| event_type | CloudFront event type | `string` | n/a | yes |
| memory_size | Memory in MB | `number` | tier default | no |
| timeout | Timeout in seconds | `number` | tier default | no |
| execution_role_arn | Existing IAM role ARN | `string` | `null` | no |
| log_retention_days | Log retention in days | `number` | tier default | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Lambda function ID |
| arn | Lambda function ARN |
| name | Lambda function name |
| qualified_arn | Qualified ARN (versioned) for CloudFront association |
| version | Published version number |
| config | Resolved configuration (qualified_arn, version, event_type, execution_role_arn, log_group_name, memory_size, timeout) |
