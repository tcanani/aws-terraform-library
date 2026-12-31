# AgentCore Stack Composition

AI agents on Amazon Bedrock AgentCore: a runtime to host the agent, memory to keep context and a gateway to its tools.

## What's Included

| Component | Module | Required | Description |
|------------|--------|-------------|-----------|
| Runtime | `agentcore-runtime` | Yes | Serverless hosting, one microVM per session |
| Memory | `agentcore-memory` | No (on by default) | Keeps knowledge and preferences |
| Gateway | `agentcore-gateway` | No (off by default) | MCP proxy to Lambda and external tools |

## Usage

### Agent with memory

```hcl
module "agent" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/agentcore-stack?ref=main"

  name        = "my-agent"
  environment = "production"
  tier        = "starter"

  artifact_type = "container"
  container_uri = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-agent:latest"
}
```

### Agent with memory and gateway

```hcl
module "agent" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/agentcore-stack?ref=main"

  name        = "my-agent"
  environment = "production"
  tier        = "standard"

  artifact_type = "container"
  container_uri = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-agent:latest"

  create_gateway = true
  gateway_targets = {
    weather = {
      target_type = "lambda"
      lambda_arn  = aws_lambda_function.weather.arn
    }
  }

  runtime_environment_variables = {
    MODEL_ID = "anthropic.claude-sonnet-4-20250514"
  }
}
```

## Environment Variables

The composition sets these variables in the runtime:

| Variable | When | Value |
|----------|----------|-------|
| `AGENTCORE_MEMORY_ID` | `create_memory = true` | ID of the memory |
| `AGENTCORE_GATEWAY_URL` | `create_gateway = true` | MCP address of the gateway |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.58, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| artifact_type | Artifact type: container (ECR image) or code (S3 Python package) | `string` | `"container"` | no |
| code_entry_point | Entry point files for code artifact | `list(string)` | <pre>[<br/>  "main.py"<br/>]</pre> | no |
| code_runtime | Python runtime version for code artifact | `string` | `"PYTHON_3_12"` | no |
| code_s3_bucket | S3 bucket containing agent code (required when artifact_type = code) | `string` | `null` | no |
| code_s3_prefix | S3 prefix for agent code | `string` | `null` | no |
| container_uri | ECR image URI (required when artifact_type = container) | `string` | `null` | no |
| create_gateway | Create gateway component for tool integration | `bool` | `false` | no |
| create_memory | Create memory component for context persistence | `bool` | `true` | no |
| gateway_interceptors | Lambda interceptor configurations for gateway (max 2) | <pre>list(object({<br/>    lambda_arn          = string<br/>    interception_points = list(string)<br/>  }))</pre> | `[]` | no |
| gateway_targets | Map of gateway targets | <pre>map(object({<br/>    description           = optional(string)<br/>    target_type           = string<br/>    lambda_arn            = optional(string)<br/>    tool_schema           = optional(string)<br/>    mcp_server_url        = optional(string)<br/>    mcp_server_secret_arn = optional(string)<br/>    credential_provider = optional(object({<br/>      type                    = string<br/>      credential_provider_arn = string<br/>      scopes                  = optional(list(string), [])<br/>      api_key_header_name     = optional(string)<br/>    }))<br/>  }))</pre> | `{}` | no |
| jwt_allowed_audience | List of allowed JWT audiences | `list(string)` | `[]` | no |
| jwt_discovery_url | OIDC discovery URL (shared between runtime and gateway) | `string` | `null` | no |
| memory_encryption_key_arn | KMS key ARN for memory encryption | `string` | `null` | no |
| memory_strategies | Custom memory strategies (empty = tier defaults) | <pre>map(object({<br/>    type                  = string<br/>    description           = optional(string)<br/>    namespaces            = list(string)<br/>    reflection_namespaces = optional(list(string))<br/>    configuration = optional(object({<br/>      type = string<br/>      extraction = optional(object({<br/>        model_id         = string<br/>        append_to_prompt = string<br/>      }))<br/>      consolidation = optional(object({<br/>        model_id         = string<br/>        append_to_prompt = string<br/>      }))<br/>      reflection = optional(object({<br/>        model_id         = string<br/>        append_to_prompt = string<br/>        namespaces       = list(string)<br/>      }))<br/>    }))<br/>  }))</pre> | `{}` | no |
| runtime_environment_variables | Additional environment variables for the runtime | `map(string)` | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |
| vpc_security_group_ids | List of security group IDs for VPC mode | `list(string)` | `[]` | no |
| vpc_subnet_ids | List of subnet IDs for VPC mode | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| config | Resolved configuration for this AgentCore stack |
| gateway_id | AgentCore gateway ID |
| gateway_url | AgentCore gateway MCP endpoint URL |
| memory_arn | AgentCore memory ARN |
| memory_id | AgentCore memory ID |
| runtime_arn | AgentCore runtime ARN |
| runtime_id | AgentCore runtime ID |
| runtime_name | AgentCore runtime name |
<!-- END_TF_DOCS -->
