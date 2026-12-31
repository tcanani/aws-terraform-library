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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/serverless-tier?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/serverless-tier?ref=main"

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
| api_routes | Map of API routes with method and path | <pre>map(object({<br/>    method = string<br/>    path   = string<br/>  }))</pre> | `{}` | no |
| create_api_gateway | Create an API Gateway | `bool` | `true` | no |
| create_dynamodb | Create a DynamoDB table | `bool` | `false` | no |
| dynamodb_hash_key | DynamoDB partition key attribute name | `string` | `"id"` | no |
| dynamodb_hash_key_type | DynamoDB partition key type: S, N, or B | `string` | `"S"` | no |
| dynamodb_range_key | DynamoDB sort key attribute name (optional) | `string` | `null` | no |
| environment_variables | Environment variables for the Lambda function | `map(string)` | `{}` | no |
| filename | Path to the function deployment package (local .zip file) | `string` | `null` | no |
| handler | Function entrypoint (e.g., index.handler) | `string` | `null` | no |
| image_uri | ECR image URI for container-based Lambda | `string` | `null` | no |
| lambda_policy_statements | Extra permissions for the function. Access to the resources created by this composition is already included | <pre>list(object({<br/>    actions   = list(string)<br/>    resources = list(string)<br/>  }))</pre> | `[]` | no |
| package_type | Lambda deployment package type: Zip or Image | `string` | `"Zip"` | no |
| runtime | Lambda runtime (e.g., python3.13, nodejs24.x) | `string` | `null` | no |
| s3_bucket | S3 bucket containing the function deployment package | `string` | `null` | no |
| s3_key | S3 key of the function deployment package | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |
| vpc_security_group_ids | List of security group IDs for VPC-attached Lambda | `list(string)` | `[]` | no |
| vpc_subnet_ids | List of subnet IDs for VPC-attached Lambda | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| api_endpoint | API Gateway endpoint URL |
| api_execution_arn | API Gateway execution ARN |
| api_gateway_id | API Gateway ID |
| config | Resolved configuration for this serverless tier |
| dynamodb_table_arn | DynamoDB table ARN |
| dynamodb_table_name | DynamoDB table name |
| lambda_function_arn | Lambda function ARN |
| lambda_function_name | Lambda function name |
| lambda_invoke_arn | Lambda invoke ARN |
| lambda_log_group_name | Lambda CloudWatch log group name |
<!-- END_TF_DOCS -->
