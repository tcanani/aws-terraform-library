# Serverless Tier Composition

Terraform composition that combines Lambda, API Gateway, and DynamoDB into a complete serverless backend.

## What's Included

- **Lambda** function with configurable runtime, handler, and deployment options
- **API Gateway** (HTTP API) with routes pointing to Lambda (optional)
- **DynamoDB** table with automatic table name injection into Lambda env vars (optional)
- Automatic wiring of API Gateway -> Lambda permissions

## Usage

### Minimal (Lambda + API Gateway)

```hcl
module "serverless" {
  source = "path/to/compositions/serverless-tier"

  name        = "myapi"
  environment = "dev"
  tier        = "starter"

  runtime  = "nodejs24.x"
  handler  = "index.handler"
  filename = "function.zip"

  api_routes = {
    get_items = {
      method = "GET"
      path   = "/items"
    }
    create_item = {
      method = "POST"
      path   = "/items"
    }
  }
}
```

### Full Stack (Lambda + API Gateway + DynamoDB)

```hcl
module "serverless" {
  source = "path/to/compositions/serverless-tier"

  name        = "myapi"
  environment = "production"
  tier        = "standard"

  runtime  = "python3.13"
  handler  = "app.handler"
  filename = "lambda.zip"

  create_api_gateway = true
  api_routes = {
    get_items = {
      method = "GET"
      path   = "/items"
    }
  }

  create_dynamodb        = true
  dynamodb_hash_key      = "pk"
  dynamodb_hash_key_type = "S"
  dynamodb_range_key     = "sk"

  environment_variables = {
    LOG_LEVEL = "INFO"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
