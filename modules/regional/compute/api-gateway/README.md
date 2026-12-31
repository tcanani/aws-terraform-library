# API Gateway Module

Creates an AWS API Gateway v2 (HTTP API) with configurable routes, integrations, access logging, and optional custom domain.

## Features

- HTTP and WebSocket protocol support
- Route and integration management via for_each
- CORS configuration
- Access logging to CloudWatch (Standard/Enterprise)
- Configurable throttling per tier
- Custom domain with TLS 1.2
- Auto-deploy stages

## Usage

### Basic (with tier)

```hcl
module "api_gateway" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/api-gateway?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### With Lambda Integration

```hcl
module "api_gateway" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/api-gateway?ref=main"

  name        = "myapp-api"
  environment = "production"
  tier        = "standard"

  cors_configuration = {
    allow_origins = ["https://myapp.com"]
    allow_methods = ["GET", "POST", "PUT", "DELETE"]
    allow_headers = ["Content-Type", "Authorization"]
    max_age       = 3600
  }

  routes = {
    get_items = {
      method          = "GET"
      path            = "/items"
      integration_uri = module.lambda.config.invoke_arn
    }
    create_item = {
      method          = "POST"
      path            = "/items"
      integration_uri = module.lambda.config.invoke_arn
    }
  }
}
```

### With Custom Domain

```hcl
module "api_gateway" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/api-gateway?ref=main"

  name        = "myapp-api"
  environment = "production"
  tier        = "enterprise"

  domain_name     = "api.myapp.com"
  certificate_arn = module.acm.arn

  routes = {
    proxy = {
      method          = "ANY"
      path            = "/{proxy+}"
      integration_uri = module.lambda.config.invoke_arn
    }
  }
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Access Logs | No | Yes | Yes |
| Throttling Rate | 100 rps | 1000 rps | 5000 rps |
| Throttling Burst | 50 | 500 | 2500 |
| Auto Deploy | Yes | Yes | Yes |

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
| name | Name prefix for all resources | `string` | n/a | yes |
| auto_deploy | Whether updates are automatically deployed (overrides tier default) | `bool` | `null` | no |
| certificate_arn | ACM certificate ARN for custom domain | `string` | `null` | no |
| cors_configuration | CORS configuration for the API | <pre>object({<br/>    allow_origins     = optional(list(string), ["*"])<br/>    allow_methods     = optional(list(string), ["*"])<br/>    allow_headers     = optional(list(string), ["*"])<br/>    expose_headers    = optional(list(string), [])<br/>    max_age           = optional(number, 0)<br/>    allow_credentials = optional(bool, false)<br/>  })</pre> | `null` | no |
| description | Description of the API Gateway | `string` | `null` | no |
| domain_name | Custom domain name for the API | `string` | `null` | no |
| enable_access_logs | Enable access logging to CloudWatch (overrides tier default) | `bool` | `null` | no |
| jwt_authorizers | Map of JWT authorizers, such as a Cognito user pool. Routes refer to them by key | <pre>map(object({<br/>    issuer           = string<br/>    audience         = list(string)<br/>    identity_sources = optional(list(string), ["$request.header.Authorization"])<br/>  }))</pre> | `{}` | no |
| log_retention_days | CloudWatch log group retention in days | `number` | `14` | no |
| protocol_type | API protocol type: HTTP or WEBSOCKET | `string` | `"HTTP"` | no |
| routes | Map of API routes with their integrations | <pre>map(object({<br/>    method             = string<br/>    path               = string<br/>    integration_type   = optional(string, "AWS_PROXY")<br/>    integration_uri    = string<br/>    authorization_type = optional(string, "NONE")<br/>    authorizer_id      = optional(string)<br/>    jwt_authorizer     = optional(string) # key of jwt_authorizers<br/>  }))</pre> | `{}` | no |
| stage_name | Name of the default stage | `string` | `"$default"` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| throttling_burst_limit | Throttling burst limit (overrides tier default) | `number` | `null` | no |
| throttling_rate_limit | Throttling rate limit in requests per second (overrides tier default) | `number` | `null` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | API Gateway ARN |
| config | Resolved configuration for this API Gateway |
| id | API Gateway ID |
| name | API Gateway name |
<!-- END_TF_DOCS -->
