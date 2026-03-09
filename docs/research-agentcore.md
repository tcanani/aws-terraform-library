# Research: AWS Bedrock AgentCore — Suporte no Terraform Provider

**Data:** 2026-03-09
**Contexto:** Investigação para planejar novos módulos na biblioteca

---

## Sumário Executivo

O suporte ao AWS Bedrock AgentCore no provider `hashicorp/aws` foi introduzido na versão **v6.17.0** (outubro 2025) e está completo na v6.25.0+. São **11 recursos** no total, cobrindo Runtime, Gateway, Memory, Browser, Code Interpreter e Identity/Credentials. A maioria dos recursos está GA. O provider `hashicorp/awscc` oferece cobertura complementar via CloudFormation.

---

## 1. Inventário Completo de Recursos

### Tabela de Recursos por Versão de Introdução

| Recurso Terraform | Introduzido em | Status |
|---|---|---|
| `aws_bedrockagentcore_agent_runtime` | v6.17.0 | GA |
| `aws_bedrockagentcore_agent_runtime_endpoint` | v6.17.0 | GA |
| `aws_bedrockagentcore_api_key_credential_provider` | v6.17.0 | GA |
| `aws_bedrockagentcore_browser` | v6.17.0 | GA (breaking change em v6.21) |
| `aws_bedrockagentcore_code_interpreter` | v6.17.0 | GA |
| `aws_bedrockagentcore_gateway` | v6.17.0 → melhorado v6.19 | GA |
| `aws_bedrockagentcore_gateway_target` | v6.17.0 → melhorado v6.21 | GA |
| `aws_bedrockagentcore_memory` | v6.18.0 | GA |
| `aws_bedrockagentcore_memory_strategy` | v6.18.0 | GA (EPISODIC ainda ausente) |
| `aws_bedrockagentcore_oauth2_credential_provider` | v6.18.0 | GA |
| `aws_bedrockagentcore_workload_identity` | v6.18.0 | GA |
| `aws_bedrockagentcore_token_vault_cmk` | v6.18.0 | GA |

**Nota:** O recurso `aws_bedrockagentcore_workload_provider` mencionado na issue original (#43424) foi implementado como `aws_bedrockagentcore_workload_identity` — nome diferente do planejado.

---

## 2. AgentCore Runtime

### O que é

O AgentCore Runtime é uma plataforma serverless para hospedar agentes AI em containers. Abstrai toda a infraestrutura: escalabilidade, isolamento de sessões (microVMs dedicadas), lifecycle management, autenticação inbound/outbound e suporte a múltiplos protocolos de comunicação.

**Conceitos-chave:**
- **Versões:** imutáveis; criadas automaticamente ao atualizar o runtime. V1 = inicial.
- **Endpoints:** ponte entre chamada externa e versão específica. O endpoint `DEFAULT` aponta sempre para a versão mais recente.
- **Sessões:** cada conversa roda em microVM isolada, até 8h de vida, 15min de idle timeout.
- **Protocolos:** `HTTP` (REST), `MCP` (Model Context Protocol), `A2A` (Agent-to-Agent).
- **Network modes:** `PUBLIC` ou `VPC`.

### Recursos Terraform

#### `aws_bedrockagentcore_agent_runtime`

**Argumentos principais:**

| Argumento | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `agent_runtime_name` | string | Sim | Nome (pattern: `[a-zA-Z][a-zA-Z0-9_]{0,47}`) |
| `role_arn` | string | Sim | IAM role para permissões do runtime |
| `agent_runtime_artifact` | block | Sim | Container ou código fonte |
| `network_configuration` | block | Sim | Modo de rede (PUBLIC ou VPC) |
| `description` | string | Não | Até 4096 chars |
| `authorizer_configuration` | block | Não | JWT personalizado para autenticação inbound |
| `protocol_configuration` | block | Não | Protocolo de servidor (MCP, HTTP, A2A) |
| `lifecycle_configuration` | block | Não | Timeouts de sessão |
| `environment_variables` | map(string) | Não | Até 50 pares |
| `tags` | map(string) | Não | - |

**Bloco `agent_runtime_artifact` (tagged union — use apenas um):**

```hcl
agent_runtime_artifact {
  container_configuration {
    container_uri = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-agent:latest"
  }
}

# OU

agent_runtime_artifact {
  code_configuration {
    code {
      s3 {
        bucket     = "my-bucket"
        prefix     = "agent-code/"
        version_id = "optional"
      }
    }
    runtime     = "PYTHON_3_11"  # PYTHON_3_10 | 3_11 | 3_12 | 3_13 | 3_14
    entry_point = ["main.py"]
  }
}
```

**Bloco `network_configuration`:**

```hcl
network_configuration {
  network_mode = "PUBLIC"  # ou "VPC"

  # Obrigatório apenas quando network_mode = "VPC"
  network_mode_config {
    security_groups = ["sg-xxxxx"]
    subnets         = ["subnet-xxxxx", "subnet-yyyyy"]
  }
}
```

**Bloco `authorizer_configuration` (opcional — JWT inbound):**

```hcl
authorizer_configuration {
  custom_jwt_authorizer {
    discovery_url     = "https://idp.example.com/.well-known/openid-configuration"
    allowed_audience  = ["my-audience"]
    allowed_clients   = ["client-id-1"]
    allowed_scopes    = ["openid", "profile"]
  }
}
```

**Bloco `protocol_configuration`:**

```hcl
protocol_configuration {
  server_protocol = "MCP"  # MCP | HTTP | A2A
}
```

**Bloco `lifecycle_configuration`:**

```hcl
lifecycle_configuration {
  idle_runtime_session_timeout = 900   # segundos (padrão: 15min)
  max_lifetime                 = 28800 # segundos (padrão: 8h)
}
```

**Atributos exportados:** `agent_runtime_arn`, `agent_runtime_id`, `agent_runtime_version`, `status`, `created_at`, `last_updated_at`

**Known bug (aberto):** Em modo VPC, apenas uma subnet é enviada à API apesar de múltiplas serem especificadas (issue #46569, ainda não resolvido na v6.35+). Security groups criam ENIs persistentes (`agentic_ai`) que bloqueiam destroy.

---

#### `aws_bedrockagentcore_agent_runtime_endpoint`

```hcl
resource "aws_bedrockagentcore_agent_runtime_endpoint" "default" {
  name             = "my-endpoint"
  agent_runtime_id = aws_bedrockagentcore_agent_runtime.main.agent_runtime_id
  description      = "Optional description"
  tags             = var.tags
}
```

**Atributos:** `endpoint_arn`, `endpoint_id`, `status`, `created_at`

**Nota:** Um endpoint `DEFAULT` é criado automaticamente pela AWS quando o runtime é criado. Este recurso serve para criar endpoints adicionais (staging, prod, etc.).

---

### Padrão de Uso Típico (Runtime)

```hcl
# 1. IAM Role
resource "aws_iam_role" "runtime" {
  name               = "${var.name}-runtime-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "bedrock-agentcore.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# 2. ECR + CodeBuild (fora do escopo direto — pipeline separado)

# 3. Runtime
resource "aws_bedrockagentcore_agent_runtime" "main" {
  agent_runtime_name = var.name
  role_arn           = aws_iam_role.runtime.arn

  agent_runtime_artifact {
    container_configuration {
      container_uri = "${aws_ecr_repository.agent.repository_url}:latest"
    }
  }

  network_configuration {
    network_mode = "PUBLIC"
  }

  protocol_configuration {
    server_protocol = "MCP"
  }

  environment_variables = var.environment_variables
  tags                  = var.tags
}
```

---

## 3. AgentCore Gateway

### O que é

O Gateway é um proxy MCP gerenciado que:
- Transforma APIs REST (OpenAPI), funções Lambda e MCP servers em ferramentas MCP unificadas
- Gerencia autenticação inbound (quem acessa o gateway) e outbound (o gateway autenticando em APIs externas)
- Suporta interceptors Lambda para pré/pós-processamento de requests
- Permite descoberta semântica de ferramentas por agentes

**Analogia:** O Gateway é para ferramentas o que um API Gateway é para microserviços — mas orientado a agentes AI e protocolo MCP.

### Recursos Terraform

#### `aws_bedrockagentcore_gateway`

**Argumentos:**

| Argumento | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `name` | string | Sim | Pattern: `^([0-9a-zA-Z][-]?){1,100}$` |
| `role_arn` | string | Sim | IAM role para permissões do gateway |
| `protocol_type` | string | Sim | Apenas `"MCP"` suportado atualmente |
| `authorizer_type` | string | Sim | `"AWS_IAM"`, `"CUSTOM_JWT"`, ou `"NONE"` |
| `authorizer_configuration` | block | Condicional | Obrigatório apenas para `CUSTOM_JWT` |
| `description` | string | Não | Até 200 chars |
| `kms_key_arn` | string | Não | Criptografia em repouso |
| `exception_level` | string | Não | Apenas `"DEBUG"` como valor |
| `interceptor_configurations` | list(block) | Não | Até 2 interceptors Lambda |
| `protocol_configuration` | block | Não | Config específica do protocolo |
| `tags` | map(string) | Não | - |

**Bloco `authorizer_configuration` (obrigatório para `CUSTOM_JWT`):**

```hcl
authorizer_configuration {
  custom_jwt_authorizer {
    discovery_url     = "https://idp.example.com/.well-known/openid-configuration"
    allowed_audience  = ["my-audience"]
  }
}
```

**Bloco `interceptor_configurations` (adicionado em v6.25.0):**

```hcl
interceptor_configurations {
  lambda_arn          = aws_lambda_function.interceptor.arn
  interception_points = ["REQUEST", "RESPONSE"]  # ou apenas um
}
```

**Atributos exportados:** `gateway_arn`, `gateway_id`, `endpoint` (URL do MCP endpoint), `status`, `created_at`

**Bug resolvido:** v6.19.0 — `authorizer_configuration` era erroneamente obrigatório para `AWS_IAM`. Corrigido para opcional.

---

#### `aws_bedrockagentcore_gateway_target`

Conecta o gateway a uma ferramenta (Lambda function, API via OpenAPI/Smithy, ou MCP server externo).

**Argumentos principais:**

| Argumento | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `name` | string | Sim | Pattern: `^([0-9a-zA-Z][-]?){1,100}$` |
| `gateway_identifier` | string | Sim | ID do gateway pai |
| `target_configuration` | block | Sim | Define o tipo e configuração do target |
| `credential_provider_configurations` | list(block) | Não | Auth outbound (max: 1) |
| `description` | string | Não | Até 200 chars |

**Bloco `target_configuration` — Lambda:**

```hcl
target_configuration {
  mcp {
    lambda {
      lambda_arn    = aws_lambda_function.tool.arn
      tool_schema {
        inline_payload = jsonencode({
          # JSON Schema da ferramenta
        })
      }
    }
  }
}
```

**Bloco `target_configuration` — MCP Server externo (adicionado em v6.21.0):**

```hcl
target_configuration {
  mcp {
    mcp_server {
      url = "https://external-mcp-server.example.com/mcp"
      server_authentication {
        api_key {
          secret_arn = aws_secretsmanager_secret.api_key.arn
        }
      }
    }
  }
}
```

**Bloco `credential_provider_configurations` (auth outbound):**

```hcl
credential_provider_configurations {
  oauth2_credential_provider {
    credential_provider_arn = aws_bedrockagentcore_oauth2_credential_provider.github.arn
    scopes                  = ["repo", "read:org"]
  }
}

# OU

credential_provider_configurations {
  api_key_credential_provider {
    credential_provider_arn = aws_bedrockagentcore_api_key_credential_provider.tool_api.arn
    api_key_header_name     = "X-API-Key"
  }
}
```

**Atributos exportados:** `target_id`, `gateway_arn`, `status`, `created_at`, `last_synchronized_at`

**Known bug (v6.35.1):** `gateway_target` teve fix para "Incompatible Types" errors no schema flattening.

---

### Padrão de Uso Típico (Gateway)

```hcl
# Gateway com AWS IAM auth (sem authorizer_configuration)
resource "aws_bedrockagentcore_gateway" "main" {
  name           = "${var.name}-gateway"
  role_arn       = aws_iam_role.gateway.arn
  protocol_type  = "MCP"
  authorizer_type = "AWS_IAM"
  description    = "Unified tool gateway for ${var.name}"
  tags           = var.tags
}

# Target: Lambda tool
resource "aws_bedrockagentcore_gateway_target" "lambda_tool" {
  name               = "weather-api"
  gateway_identifier = aws_bedrockagentcore_gateway.main.gateway_id
  description        = "Weather data tool"

  target_configuration {
    mcp {
      lambda {
        lambda_arn = aws_lambda_function.weather.arn
        tool_schema {
          inline_payload = jsonencode({ ... })
        }
      }
    }
  }
}
```

---

## 4. AgentCore Memory

### O que é

O Memory é um serviço de persistência de contexto para agentes AI. Funciona em duas camadas:
1. **Short-term (eventos):** conversas enviadas via `CreateEvent` API
2. **Long-term (records):** informações extraídas e consolidadas pelos Memory Strategies

Strategies determinam *o quê* extrair das conversas e *como* estruturar os dados.

### Recursos Terraform

#### `aws_bedrockagentcore_memory`

**Argumentos:**

| Argumento | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `name` | string | Sim | Pattern: `^[a-zA-Z][a-zA-Z0-9_]{0,47}$` (ForceNew) |
| `event_expiry_duration` | number | Sim | Dias para expirar eventos (3-365) |
| `description` | string | Não | Descrição do recurso |
| `memory_execution_role_arn` | string | Não | IAM role para operações |
| `encryption_key_arn` | string | Não | KMS key ARN (ForceNew) |
| `tags` | map(string) | Não | - |

```hcl
resource "aws_bedrockagentcore_memory" "agent" {
  name                       = "my_agent_memory"
  event_expiry_duration      = 30
  description                = "Conversation context for my agent"
  memory_execution_role_arn  = aws_iam_role.memory.arn
  tags                       = var.tags
}
```

**Atributos exportados:** `memory_id`, `memory_arn`, `status`, `created_at`, `updated_at`, `failure_reason`

---

#### `aws_bedrockagentcore_memory_strategy`

**Recurso separado** — strategies não são blocos dentro de `aws_bedrockagentcore_memory`.

**Argumentos:**

| Argumento | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `name` | string | Sim | Nome da strategy |
| `memory_id` | string | Sim | ID do memory pai (ForceNew) |
| `type` | string | Sim | `SEMANTIC`, `SUMMARIZATION`, `USER_PREFERENCE`, `CUSTOM` (ForceNew) |
| `description` | string | Não | - |
| `namespaces` | list(string) | Não | Padrões de namespace; suporta `{sessionId}`, `{actorId}`, etc. |
| `configuration` | block | Condicional | Obrigatório para `CUSTOM` |

**Strategy types suportados:**

| Tipo | Descrição | Limite por Memory |
|---|---|---|
| `SEMANTIC` | Extrai fatos e conhecimentos como vectors embeddings | 1 |
| `SUMMARIZATION` | Resumo contínuo da conversa por sessão | 1 |
| `USER_PREFERENCE` | Preferências, estilos e escolhas do usuário | 1 |
| `CUSTOM` | Pipeline customizado com modelos próprios | Múltiplos (até 6 total) |

**Limite:** máximo de 6 strategies por memory. EPISODIC ainda não suportado pelo Terraform (issue #45599 aberta).

```hcl
# Strategy built-in (sem configuration block)
resource "aws_bedrockagentcore_memory_strategy" "semantic" {
  name        = "facts-strategy"
  memory_id   = aws_bedrockagentcore_memory.agent.memory_id
  type        = "SEMANTIC"
  description = "Extracts factual knowledge"
  namespaces  = ["default"]
}

resource "aws_bedrockagentcore_memory_strategy" "summary" {
  name       = "session-summary"
  memory_id  = aws_bedrockagentcore_memory.agent.memory_id
  type       = "SUMMARIZATION"
  namespaces = ["{sessionId}"]
}

# Strategy CUSTOM (com configuration)
resource "aws_bedrockagentcore_memory_strategy" "custom" {
  name                     = "custom-extraction"
  memory_id                = aws_bedrockagentcore_memory.agent.memory_id
  type                     = "CUSTOM"
  memory_execution_role_arn = aws_iam_role.memory.arn

  configuration {
    type = "SEMANTIC_OVERRIDE"

    extraction {
      model_id          = "amazon.nova-lite-v1:0"
      append_to_prompt  = "Focus on technical details."
    }

    consolidation {
      model_id         = "amazon.nova-lite-v1:0"
      append_to_prompt = "Consolidate technical facts."
    }
  }
}
```

---

## 5. Recursos Complementares (Identity & Credentials)

### `aws_bedrockagentcore_api_key_credential_provider`

Armazena uma API key no Secrets Manager e expõe como provider para uso em gateway targets.

```hcl
resource "aws_bedrockagentcore_api_key_credential_provider" "github" {
  name    = "github-api-key"
  api_key = var.github_api_key  # Sensível — use variável ou data source
  tags    = var.tags
}
# Exporta: credential_provider_arn, api_key_secret_arn.secret_arn
```

### `aws_bedrockagentcore_oauth2_credential_provider`

Configura OAuth2 para acesso do agente a serviços externos. Suporta 24+ vendors pré-configurados.

**Vendors suportados:** Google, GitHub, Slack, Salesforce, Microsoft, Atlassian, LinkedIn, Okta, Auth0, Cognito, Zoom, HubSpot, e outros `CustomOauth2`.

```hcl
resource "aws_bedrockagentcore_oauth2_credential_provider" "github" {
  name                       = "github-oauth"
  credential_provider_vendor = "GithubOauth2"

  oauth2_provider_config_input {
    github_oauth2_provider_config {
      client_id     = var.github_client_id
      client_secret = var.github_client_secret
    }
  }
  tags = var.tags
}
```

Para `CustomOauth2`:

```hcl
oauth2_provider_config_input {
  custom_oauth2_provider_config {
    client_id     = var.client_id
    client_secret = var.client_secret
    oauth_discovery {
      discovery_url = "https://idp.example.com/.well-known/openid-configuration"
    }
  }
}
```

### `aws_bedrockagentcore_workload_identity`

Registra identidade do agente/workload para OAuth2 flows. Necessário quando o agente precisa de tokens delegados do usuário.

```hcl
resource "aws_bedrockagentcore_workload_identity" "agent" {
  name = "my-agent-workload"
  allowed_resource_oauth2_return_urls = [
    "https://my-agent.example.com/oauth/callback"
  ]
  tags = var.tags
}
```

### `aws_bedrockagentcore_token_vault_cmk`

Configura CMK (Customer Managed Key) para criptografar tokens no vault de identidade.

```hcl
resource "aws_bedrockagentcore_token_vault_cmk" "main" {
  kms_key_arn = aws_kms_key.agentcore.arn
}
```

---

## 6. Browser e Code Interpreter

### `aws_bedrockagentcore_browser`

Capacidade de navegação web gerenciada para agentes.

```hcl
resource "aws_bedrockagentcore_browser" "main" {
  name        = "my_agent_browser"
  description = "Web browsing capability"

  network_configuration {
    network_mode = "PUBLIC"  # PUBLIC ou VPC

    # Para VPC (renomeado em v6.21 de network_mode_config para vpc_config)
    vpc_config {
      security_groups = ["sg-xxxxx"]
      subnets         = ["subnet-xxxxx"]
    }
  }

  tags = var.tags
}
```

**Breaking change em v6.21.0:** `network_configuration.network_mode_config` renomeado para `network_configuration.vpc_config`.

**Atributos:** `browser_id`, `browser_arn`, `status`

### `aws_bedrockagentcore_code_interpreter`

Ambiente sandbox para execução de código Python pelo agente.

```hcl
resource "aws_bedrockagentcore_code_interpreter" "main" {
  name        = "my_agent_interpreter"
  description = "Secure Python execution environment"

  network_configuration {
    network_mode = "SANDBOX"  # SANDBOX ou VPC

    vpc_config {  # Apenas para VPC
      security_groups = ["sg-xxxxx"]
      subnets         = ["subnet-xxxxx"]
    }
  }

  tags = var.tags
}
```

**Atributos:** `code_interpreter_id`, `code_interpreter_arn`, `status`

---

## 7. Provider `awscc` como Alternativa

Para recursos ainda não disponíveis no `hashicorp/aws`, o provider `hashicorp/awscc` (CloudFormation Cloud Control) oferece cobertura via CloudFormation:

- `awscc_bedrockagentcore_runtime` — runtime com type CODE ou CONTAINER
- `awscc_bedrockagentcore_runtime_endpoint`
- `awscc_bedrockagentcore_memory`
- `awscc_bedrockagentcore_gateway`

O módulo oficial `aws-ia/terraform-aws-agentcore` usa `awscc` como provider principal e requer `awscc >= 1.30.0`.

---

## 8. Arquitetura Típica de Composição

### Agente simples (runtime + memory)

```
aws_bedrockagentcore_agent_runtime
  └── aws_bedrockagentcore_agent_runtime_endpoint
  └── aws_bedrockagentcore_memory
        └── aws_bedrockagentcore_memory_strategy (SEMANTIC)
        └── aws_bedrockagentcore_memory_strategy (SUMMARIZATION)
```

### Agente com ferramentas externas (runtime + gateway + credentials)

```
aws_bedrockagentcore_agent_runtime
  └── [env var: gateway endpoint URL]

aws_bedrockagentcore_gateway
  └── aws_bedrockagentcore_gateway_target (Lambda tool)
  └── aws_bedrockagentcore_gateway_target (external MCP server)
        └── aws_bedrockagentcore_oauth2_credential_provider
        └── aws_bedrockagentcore_api_key_credential_provider

aws_bedrockagentcore_workload_identity (quando auth delegado é necessário)
aws_bedrockagentcore_token_vault_cmk (enterprise — CMK para tokens)
```

### Agente completo (weather agent pattern — aws-ia reference)

```
aws_bedrockagentcore_agent_runtime
  ├── aws_bedrockagentcore_browser
  ├── aws_bedrockagentcore_code_interpreter
  └── aws_bedrockagentcore_memory
        └── aws_bedrockagentcore_memory_strategy
```

---

## 9. IAM Patterns Necessários

### Runtime execution role

```hcl
# Trust policy
{
  "Service": "bedrock-agentcore.amazonaws.com"
  "Action": "sts:AssumeRole"
}

# Permissões típicas
- bedrock:InvokeModel
- bedrock:InvokeModelWithResponseStream
- bedrockagentcore:*  (ou mais granular)
- secretsmanager:GetSecretValue  (para credenciais)
- ecr:GetAuthorizationToken, ecr:BatchGetImage  (para containers)
```

### Gateway execution role

```hcl
{
  "Service": "bedrock-agentcore.amazonaws.com"
  "Action": "sts:AssumeRole"
}
# Permissões: lambda:InvokeFunction, secretsmanager:GetSecretValue
```

### Memory execution role

```hcl
{
  "Service": "bedrock-agentcore-memory.amazonaws.com"
  "Action": "sts:AssumeRole"
}
# Permissões: bedrock:InvokeModel (para extração/consolidação)
```

---

## 10. Known Issues e Limitações Ativas

| Issue | Recurso | Versão | Status |
|---|---|---|---|
| VPC: só 1 subnet enviada à API (deveria enviar múltiplas) | `agent_runtime` | #46569 | Aberto |
| ENIs `agentic_ai` bloqueiam destroy em modo VPC | `agent_runtime` | #46569 | Aberto |
| EPISODIC memory strategy não suportada | `memory_strategy` | #45599 | Aberto |
| `grant_type` ausente para OAuth credential provider | `gateway_target` | #46128 | Aberto |
| `authorizer_configuration` obrigatório para AWS_IAM | `gateway` | #44808 | Resolvido em v6.19 |
| MCP server target ausente | `gateway_target` | #44976 | Resolvido em v6.21 |
| Interceptor configurations ausentes | `gateway` | #45331 | Resolvido em v6.25 |
| `network_mode_config` → `vpc_config` rename | `browser` | - | Breaking em v6.21 |

---

## 11. Módulo de Referência

**`aws-ia/terraform-aws-agentcore`** (community, não oficial AWS)
- URL: https://github.com/aws-ia/terraform-aws-agentcore
- Requer: Terraform >= 1.14, `hashicorp/aws` >= 6.18, `hashicorp/awscc` >= 1.30
- Usa `awscc` como provider principal (não `hashicorp/aws`)
- Cobre: runtimes (CODE + CONTAINER), endpoints, memories, gateways, targets, browsers, code interpreters
- Inclui: CodeBuild automático para builds ARM64, S3 para code packages, ECR para containers

**Amostras oficiais AWS:** https://github.com/awslabs/amazon-bedrock-agentcore-samples/tree/main/04-infrastructure-as-code/terraform

---

## 12. Recomendações para Novos Módulos

### Módulos a criar

**`regional/compute/agentcore-runtime`**
- Recursos: `aws_bedrockagentcore_agent_runtime` + `aws_bedrockagentcore_agent_runtime_endpoint`
- Tier defaults: basic (PUBLIC, sem endpoint extra), starter+ (MCP protocol, endpoint nomeado)
- Inputs obrigatórios: `container_uri` ou `code_s3_bucket`+`code_entry_point`, `role_arn`
- Cuidado: bug VPC subnets (#46569) — documentar limitação e sugerir single subnet por ora

**`regional/ai/agentcore-gateway`**
- Recursos: `aws_bedrockagentcore_gateway` + `aws_bedrockagentcore_gateway_target` (list)
- Tier defaults: basic/starter (AWS_IAM), standard+ (CUSTOM_JWT com interceptors)
- Input: lista de targets com type (lambda/mcp_server) e configuração

**`regional/ai/agentcore-memory`**
- Recursos: `aws_bedrockagentcore_memory` + `aws_bedrockagentcore_memory_strategy` (list)
- Tier defaults: basic (SEMANTIC + SUMMARIZATION, 30 dias), standard+ (+ USER_PREFERENCE, 90 dias, KMS)
- Limit: máximo 6 strategies por memory

### Composição a criar

**`agentcore-stack`**
- Combina: `agentcore-runtime` + `agentcore-memory` + `agentcore-gateway` (opcional)
- Cria IAM roles automáticos para cada componente
- Pattern: runtime recebe endpoint URLs de browser/code_interpreter/memory como env vars

### Versão mínima do provider

Usar `>= 6.25.0` para ter todos os recursos GA incluindo interceptors. O projeto já usa `>= 6.0, < 7.0` — apenas atualizar a restrição lower bound nos módulos AgentCore.

---

## Fontes

- [Issue #43424 — Bedrock AgentCore Support (hashicorp/terraform-provider-aws)](https://github.com/hashicorp/terraform-provider-aws/issues/43424)
- [aws-ia/terraform-aws-agentcore (GitHub)](https://github.com/aws-ia/terraform-aws-agentcore)
- [awslabs/amazon-bedrock-agentcore-samples/terraform](https://github.com/awslabs/amazon-bedrock-agentcore-samples/tree/main/04-infrastructure-as-code/terraform)
- [AWS CLI — create-agent-runtime](https://docs.aws.amazon.com/cli/latest/reference/bedrock-agentcore-control/create-agent-runtime.html)
- [AWS CLI — create-oauth2-credential-provider](https://docs.aws.amazon.com/cli/latest/reference/bedrock-agentcore-control/create-oauth2-credential-provider.html)
- [CloudFormation — AWS::BedrockAgentCore::Memory](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-resource-bedrockagentcore-memory.html)
- [CloudFormation — AWS::BedrockAgentCore::Gateway](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-resource-bedrockagentcore-gateway.html)
- [CloudFormation — AWS::BedrockAgentCore::GatewayTarget](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-resource-bedrockagentcore-gatewaytarget.html)
- [AgentCore Runtime — How it works (AWS Docs)](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/runtime-how-it-works.html)
- [AgentCore Gateway — Overview (AWS Docs)](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/gateway.html)
- [AgentCore Memory Strategies (AWS Docs)](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/memory-strategies.html)
- [Issue #44808 — gateway authorizer_configuration fix (v6.19)](https://github.com/hashicorp/terraform-provider-aws/issues/44808)
- [Issue #44976 — gateway_target mcp_server support (v6.21)](https://github.com/hashicorp/terraform-provider-aws/issues/44976)
- [Issue #45331 — gateway interceptor support (v6.25)](https://github.com/hashicorp/terraform-provider-aws/issues/45331)
- [Issue #45599 — memory_strategy EPISODIC missing](https://github.com/hashicorp/terraform-provider-aws/issues/45599)
- [Issue #46569 — agent_runtime VPC subnet bug (aberto)](https://github.com/hashicorp/terraform-provider-aws/issues/46569)
- [terraform-provider-aws releases](https://github.com/hashicorp/terraform-provider-aws/releases)
