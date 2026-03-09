# AgentCore Stack Composition

Composição completa para agentes AI no Amazon Bedrock AgentCore. Combina Runtime (hosting serverless), Memory (persistência de contexto) e Gateway (integração de ferramentas).

## Componentes

| Componente | Módulo | Obrigatório | Descrição |
|------------|--------|-------------|-----------|
| Runtime | `agentcore-runtime` | Sim | Hosting serverless com microVM por sessão |
| Memory | `agentcore-memory` | Não (default: sim) | Persistência de conhecimento e preferências |
| Gateway | `agentcore-gateway` | Não (default: não) | Proxy MCP para ferramentas Lambda/externas |

## Uso

### Agente simples com memória

```hcl
module "agent" {
  source = "../../compositions/agentcore-stack"

  name        = "my-agent"
  environment = "production"
  tier        = "starter"

  artifact_type = "container"
  container_uri = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-agent:latest"
}
```

### Agente completo com gateway

```hcl
module "agent" {
  source = "../../compositions/agentcore-stack"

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

## Auto-Injection

A composição injeta automaticamente env vars no runtime:

| Variable | Condição | Valor |
|----------|----------|-------|
| `AGENTCORE_MEMORY_ID` | `create_memory = true` | ID do memory criado |
| `AGENTCORE_GATEWAY_URL` | `create_gateway = true` | URL MCP do gateway |
