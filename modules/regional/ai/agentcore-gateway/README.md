# AgentCore Gateway Module

Gateway MCP gerenciado para expor ferramentas (Lambda functions, MCP servers externos) de forma unificada para agentes AI.

## Recursos criados

- `aws_bedrockagentcore_gateway` — Gateway com protocolo MCP e auth configurável
- `aws_bedrockagentcore_gateway_target` — Targets (Lambda ou MCP server) via `for_each`
- `aws_iam_role` + `aws_iam_role_policy` — IAM role de execução (condicional)

## Uso

```hcl
module "agentcore_gateway" {
  source = "../../modules/regional/ai/agentcore-gateway"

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
Invoca uma Lambda function como ferramenta MCP. Tool schema define os inputs/outputs.

### MCP Server
Proxy para um servidor MCP externo. Suporta autenticação via API key (Secrets Manager).

## Known Limitations

- **`protocol_type` é sempre `MCP`** — único valor suportado actualmente
- **Máximo 2 interceptors** por gateway
- **Requer provider `hashicorp/aws >= 6.25`** para suporte a interceptors
