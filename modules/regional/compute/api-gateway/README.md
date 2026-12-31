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
  source = "../../modules/regional/compute/api-gateway"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### With Lambda Integration

```hcl
module "api_gateway" {
  source = "../../modules/regional/compute/api-gateway"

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
  source = "../../modules/regional/compute/api-gateway"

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
| description | API description | `string` | auto | no |
| protocol_type | HTTP or WEBSOCKET | `string` | `"HTTP"` | no |
| cors_configuration | CORS settings | `object` | `null` | no |
| stage_name | Stage name | `string` | `"$default"` | no |
| auto_deploy | Auto-deploy stage | `bool` | tier default | no |
| enable_access_logs | Enable access logging | `bool` | tier default | no |
| log_retention_days | Log retention in days | `number` | `14` | no |
| throttling_burst_limit | Burst limit | `number` | tier default | no |
| throttling_rate_limit | Rate limit (rps) | `number` | tier default | no |
| routes | Map of route configs | `map(object)` | `{}` | no |
| jwt_authorizers | Map of JWT authorizers (`issuer`, `audience`). A route uses one through `jwt_authorizer` | `map(object)` | `{}` | no |
| domain_name | Custom domain | `string` | `null` | no |
| certificate_arn | ACM cert ARN | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | API Gateway ID |
| arn | API Gateway ARN |
| name | API Gateway name |
| config | Resolved configuration (api_endpoint, execution_arn, stage_id, log_group_name) |
