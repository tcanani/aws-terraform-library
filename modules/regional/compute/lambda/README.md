# Lambda Module

Creates an AWS Lambda function with optional IAM execution role, CloudWatch log group, VPC configuration, and resource-based permissions.

## Features

- Zip and Container Image deployment support
- Automatic IAM execution role creation (or bring your own)
- VPC attachment support (Enterprise tier)
- X-Ray tracing (Standard/Enterprise)
- CloudWatch log group with configurable retention
- Resource-based permissions (for API Gateway, S3, etc.)
- KMS encryption for environment variables
- Configurable architectures (x86_64, arm64)

## Usage

### Basic (with tier)

```hcl
module "lambda" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/lambda?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  runtime  = "python3.13"
  handler  = "index.handler"
  filename = "lambda.zip"
}
```

### With API Gateway Permission

```hcl
module "lambda" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/lambda?ref=main"

  name        = "myapp-api"
  environment = "production"
  tier        = "standard"

  runtime  = "nodejs24.x"
  handler  = "index.handler"
  filename = "function.zip"

  environment_variables = {
    TABLE_NAME = "my-table"
    STAGE      = "production"
  }

  permissions = [
    {
      statement_id = "AllowAPIGateway"
      principal    = "apigateway.amazonaws.com"
      source_arn   = "arn:aws:execute-api:us-east-1:123456789012:abc123/*"
    }
  ]
}
```

### Enterprise with VPC

```hcl
module "lambda" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/lambda?ref=main"

  name        = "myapp-vpc"
  environment = "production"
  tier        = "enterprise"

  runtime  = "python3.13"
  handler  = "index.handler"
  filename = "lambda.zip"

  vpc_subnet_ids         = ["subnet-abc123", "subnet-def456"]
  vpc_security_group_ids = ["sg-abc123"]
}
```

### Container Image

```hcl
module "lambda" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/lambda?ref=main"

  name        = "myapp-container"
  environment = "production"
  tier        = "standard"

  package_type = "Image"
  image_uri    = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-function:latest"
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Memory Size | 128 MB | 256 MB | 512 MB |
| Timeout | 30s | 60s | 120s |
| Tracing | PassThrough | Active | Active |
| VPC Support | No | No | Yes |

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
| architectures | Instruction set architecture (x86_64 or arm64) | `list(string)` | <pre>[<br/>  "x86_64"<br/>]</pre> | no |
| description | Description of the Lambda function | `string` | `null` | no |
| environment_variables | Environment variables for the Lambda function | `map(string)` | `{}` | no |
| ephemeral_storage_size | Ephemeral storage (/tmp) size in MB (512-10240) | `number` | `512` | no |
| execution_role_arn | ARN of an existing IAM execution role (creates one if null) | `string` | `null` | no |
| filename | Path to the function deployment package (local .zip file) | `string` | `null` | no |
| handler | Function entrypoint (e.g., index.handler) | `string` | `null` | no |
| image_uri | ECR image URI for container-based Lambda | `string` | `null` | no |
| kms_key_arn | KMS key ARN for environment variable encryption | `string` | `null` | no |
| layers | List of Lambda layer ARNs to attach | `list(string)` | `[]` | no |
| log_retention_days | CloudWatch log group retention in days | `number` | `14` | no |
| memory_size | Amount of memory in MB (overrides tier default) | `number` | `null` | no |
| package_type | Lambda deployment package type: Zip or Image | `string` | `"Zip"` | no |
| permissions | List of Lambda permissions (resource-based policy statements) | <pre>list(object({<br/>    statement_id   = string<br/>    action         = optional(string, "lambda:InvokeFunction")<br/>    principal      = string<br/>    source_arn     = optional(string)<br/>    source_account = optional(string)<br/>  }))</pre> | `[]` | no |
| policy_statements | Permissions of the function, added to the role created by this module | <pre>list(object({<br/>    actions   = list(string)<br/>    resources = list(string)<br/>  }))</pre> | `[]` | no |
| reserved_concurrent_executions | Reserved concurrent executions (-1 for unreserved) | `number` | `-1` | no |
| runtime | Lambda runtime (e.g., python3.13, nodejs24.x, provided.al2023) | `string` | `null` | no |
| s3_bucket | S3 bucket containing the function deployment package | `string` | `null` | no |
| s3_key | S3 key of the function deployment package | `string` | `null` | no |
| s3_object_version | S3 object version of the function deployment package | `string` | `null` | no |
| source_code_hash | Base64-encoded SHA-256 of the package, which triggers a new deploy when it changes. When null, it is calculated from filename | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| timeout | Function timeout in seconds (overrides tier default) | `number` | `null` | no |
| tracing_mode | X-Ray tracing mode: PassThrough or Active (overrides tier default) | `string` | `null` | no |
| vpc_security_group_ids | List of security group IDs for VPC-attached Lambda | `list(string)` | `[]` | no |
| vpc_subnet_ids | List of subnet IDs for VPC-attached Lambda | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Lambda function ARN |
| config | Resolved configuration for this Lambda function |
| id | Lambda function ID |
| name | Lambda function name |
<!-- END_TF_DOCS -->
