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
  source = "../../modules/regional/compute/lambda"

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
  source = "../../modules/regional/compute/lambda"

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
  source = "../../modules/regional/compute/lambda"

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
  source = "../../modules/regional/compute/lambda"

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
| runtime | Lambda runtime | `string` | `null` | no |
| handler | Function entrypoint | `string` | `null` | no |
| filename | Local .zip file path | `string` | `null` | no |
| source_code_hash | Base64 SHA-256 of the package | `string` | calculated from `filename` | no |
| s3_bucket | S3 bucket for package | `string` | `null` | no |
| s3_key | S3 key for package | `string` | `null` | no |
| s3_object_version | S3 object version | `string` | `null` | no |
| image_uri | ECR image URI | `string` | `null` | no |
| package_type | Zip or Image | `string` | `"Zip"` | no |
| memory_size | Memory in MB | `number` | tier default | no |
| timeout | Timeout in seconds | `number` | tier default | no |
| tracing_mode | X-Ray tracing mode | `string` | tier default | no |
| reserved_concurrent_executions | Reserved concurrency | `number` | `-1` | no |
| environment_variables | Env vars map | `map(string)` | `{}` | no |
| layers | Lambda layer ARNs | `list(string)` | `[]` | no |
| architectures | CPU architecture | `list(string)` | `["x86_64"]` | no |
| ephemeral_storage_size | /tmp size in MB | `number` | `512` | no |
| execution_role_arn | Existing IAM role ARN | `string` | `null` | no |
| policy_statements | Permissions added to the role created by the module (`actions`, `resources`) | `list(object)` | `[]` | no |
| vpc_subnet_ids | VPC subnet IDs | `list(string)` | `[]` | no |
| vpc_security_group_ids | VPC security group IDs | `list(string)` | `[]` | no |
| permissions | Resource-based permissions | `list(object)` | `[]` | no |
| kms_key_arn | KMS key for env vars | `string` | `null` | no |
| log_retention_days | Log retention in days | `number` | `14` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Lambda function ID |
| arn | Lambda function ARN |
| name | Lambda function name |
| config | Resolved configuration (invoke_arn, qualified_arn, execution_role_arn, log_group_name, version) |
