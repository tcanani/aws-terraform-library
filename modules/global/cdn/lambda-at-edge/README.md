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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/cdn/lambda-at-edge?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/cdn/lambda-at-edge?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/cdn/lambda-at-edge?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  runtime    = "nodejs24.x"
  handler    = "index.handler"
  filename   = "auth.zip"
  event_type = "viewer-request"
}

module "cloudfront" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/cdn/cloudfront-alb?ref=main"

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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| event_type | CloudFront event type: viewer-request, viewer-response, origin-request, origin-response | `string` | n/a | yes |
| handler | Function entrypoint (e.g., index.handler) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| runtime | Lambda runtime (nodejs24.x, python3.13) | `string` | n/a | yes |
| description | Description of the Lambda@Edge function | `string` | `null` | no |
| execution_role_arn | ARN of an existing IAM execution role (creates one if null) | `string` | `null` | no |
| filename | Path to the function deployment package (local .zip file) | `string` | `null` | no |
| log_retention_days | CloudWatch log group retention in days | `number` | `null` | no |
| memory_size | Amount of memory in MB (overrides tier default). Viewer events: max 128 MB, origin events: max 10240 MB | `number` | `null` | no |
| s3_bucket | S3 bucket containing the function deployment package | `string` | `null` | no |
| s3_key | S3 key of the function deployment package | `string` | `null` | no |
| s3_object_version | S3 object version of the function deployment package | `string` | `null` | no |
| source_code_hash | Base64-encoded SHA-256 of the package, which triggers a new deploy when it changes. When null, it is calculated from filename | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |
| timeout | Function timeout in seconds (overrides tier default). Viewer events: max 5s, origin events: max 30s | `number` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Lambda function ARN |
| config | Resolved configuration for this Lambda@Edge function |
| id | Lambda function ID |
| name | Lambda function name |
| qualified_arn | Qualified ARN (versioned) - required for CloudFront association |
| version | Published version number |
<!-- END_TF_DOCS -->
