# AI Agent Stack

Backend for an AI agent: sign-in, API, compute, session state, documents and logs.

## What's Included

| Module | Resource | Required |
|--------|---------|-------------|
| Cognito | User Pool + App Client | Yes |
| Lambda | Function | Yes |
| API Gateway | HTTP API | Yes |
| CloudWatch Logs | Log group | Yes |
| DynamoDB | Table for state and sessions | No (on by default) |
| S3 | Bucket for documents | No (on by default) |

## Usage

```hcl
module "ai_agent" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/ai-agent-stack?ref=main"

  name        = "my-agent"
  environment = "dev"
  tier        = "standard"

  # Lambda
  runtime      = "python3.13"
  handler      = "index.handler"
  filename     = "lambda.zip"
  package_type = "Zip"

  # API Gateway
  api_routes = {
    chat = {
      method = "POST"
      path   = "/chat"
    }
    health = {
      method = "GET"
      path   = "/health"
      public = true
    }
  }

  # Cognito
  cognito_callback_urls = ["https://myapp.example.com/callback"]
  cognito_logout_urls   = ["https://myapp.example.com/logout"]

  # Optional
  create_dynamodb = true
  create_s3       = true
}
```

## Notes

- Routes require a Cognito token, except those with `public = true`.
- The function can already reach the table and the bucket created here. Use `lambda_policy_statements` for anything else.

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
| api_routes | Map of API routes with method and path. Callers need a token from the Cognito user pool, unless the route is public | <pre>map(object({<br/>    method = string<br/>    path   = string<br/>    public = optional(bool, false)<br/>  }))</pre> | `{}` | no |
| cognito_allowed_oauth_flows | Allowed OAuth flows | `list(string)` | <pre>[<br/>  "code"<br/>]</pre> | no |
| cognito_allowed_oauth_scopes | Allowed OAuth scopes | `list(string)` | <pre>[<br/>  "openid",<br/>  "email",<br/>  "profile"<br/>]</pre> | no |
| cognito_callback_urls | List of allowed callback URLs for the Cognito client | `list(string)` | <pre>[<br/>  "http://localhost:3000/callback"<br/>]</pre> | no |
| cognito_domain_prefix | Cognito hosted UI domain prefix (optional) | `string` | `null` | no |
| cognito_logout_urls | List of allowed logout URLs for the Cognito client | `list(string)` | <pre>[<br/>  "http://localhost:3000/logout"<br/>]</pre> | no |
| create_dynamodb | Create a DynamoDB table for agent state/sessions | `bool` | `true` | no |
| create_s3 | Create an S3 bucket for agent artifacts/documents | `bool` | `true` | no |
| dynamodb_hash_key | DynamoDB partition key attribute name | `string` | `"id"` | no |
| dynamodb_hash_key_type | DynamoDB partition key type: S, N, or B | `string` | `"S"` | no |
| dynamodb_range_key | DynamoDB sort key attribute name (optional) | `string` | `null` | no |
| filename | Path to the function deployment package (local .zip file) | `string` | `null` | no |
| handler | Function entrypoint (e.g., index.handler) | `string` | `null` | no |
| image_uri | ECR image URI for container-based Lambda | `string` | `null` | no |
| lambda_environment_variables | Additional environment variables for the Lambda function | `map(string)` | `{}` | no |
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
| cognito_client_id | Cognito App Client ID |
| cognito_endpoint | Cognito User Pool endpoint |
| cognito_user_pool_arn | Cognito User Pool ARN |
| cognito_user_pool_id | Cognito User Pool ID |
| config | Resolved configuration for this AI agent stack |
| dynamodb_table_arn | DynamoDB table ARN |
| dynamodb_table_name | DynamoDB table name |
| lambda_function_arn | Lambda function ARN |
| lambda_function_name | Lambda function name |
| lambda_invoke_arn | Lambda invoke ARN |
| log_group_name | CloudWatch log group name |
| s3_bucket_arn | S3 bucket ARN |
| s3_bucket_name | S3 bucket name |
<!-- END_TF_DOCS -->
