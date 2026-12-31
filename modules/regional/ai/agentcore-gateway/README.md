# AgentCore Gateway Module

Managed MCP gateway that gives AI agents a single address for their tools: Lambda functions and external MCP servers.

## Resources created

- `aws_bedrockagentcore_gateway` — MCP gateway with IAM or JWT authentication
- `aws_bedrockagentcore_gateway_target` — One target per tool: Lambda or MCP server
- `aws_iam_role` + `aws_iam_role_policy` — Execution role (when `create_role` is true)

## Usage

```hcl
module "agentcore_gateway" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/ai/agentcore-gateway?ref=main"

  name        = "my-agent"
  environment = "production"
  tier        = "starter"

  targets = {
    weather-api = {
      target_type = "lambda"
      lambda_arn  = aws_lambda_function.weather.arn
      tool_schema = jsonencode({
        name        = "get_weather"
        description = "Get current weather for a location"
        inputSchema = {
          type = "object"
          properties = {
            location = { type = "string", description = "City name" }
          }
          required = ["location"]
        }
      })
    }
    external-mcp = {
      target_type    = "mcp_server"
      mcp_server_url = "https://mcp.example.com/sse"
    }
  }
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Auth Type | AWS_IAM | AWS_IAM | CUSTOM_JWT | CUSTOM_JWT |
| Interceptors | No | No | No | Yes |

## Target Types

### Lambda
Calls a Lambda function as an MCP tool. The tool schema defines its inputs and outputs.

### MCP Server
Proxy to an external MCP server, with optional API key authentication.

## Known Limitations

- The protocol is always `MCP`
- At most 2 interceptors per gateway

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.25, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| authorizer_type | Authorizer type: AWS_IAM, CUSTOM_JWT, or NONE (overrides tier default) | `string` | `null` | no |
| description | Description of the AgentCore gateway | `string` | `null` | no |
| enable_interceptors | Enable Lambda interceptors (overrides tier default) | `bool` | `null` | no |
| execution_role_arn | ARN of an existing IAM execution role (creates one if null) | `string` | `null` | no |
| interceptors | List of Lambda interceptor configurations (max 2) | <pre>list(object({<br/>    lambda_arn          = string<br/>    interception_points = list(string)<br/>  }))</pre> | `[]` | no |
| jwt_allowed_audience | List of allowed JWT audiences | `list(string)` | `[]` | no |
| jwt_discovery_url | OIDC discovery URL (required when authorizer_type = CUSTOM_JWT) | `string` | `null` | no |
| kms_key_arn | KMS key ARN for encryption at rest | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| targets | Map of gateway targets | <pre>map(object({<br/>    description           = optional(string)<br/>    target_type           = string # "lambda" or "mcp_server"<br/>    lambda_arn            = optional(string)<br/>    tool_schema           = optional(string) # JSON string for inline_payload<br/>    mcp_server_url        = optional(string)<br/>    mcp_server_secret_arn = optional(string) # API key secret for MCP server auth<br/>    credential_provider = optional(object({<br/>      type                    = string # "oauth2" or "api_key"<br/>      credential_provider_arn = string<br/>      scopes                  = optional(list(string), [])<br/>      api_key_header_name     = optional(string)<br/>    }))<br/>  }))</pre> | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | AgentCore gateway ARN |
| config | Resolved configuration for this AgentCore gateway |
| id | AgentCore gateway ID |
| name | AgentCore gateway name |
<!-- END_TF_DOCS -->
