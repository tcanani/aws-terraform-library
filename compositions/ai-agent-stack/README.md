# AI Agent Stack

Composição que combina módulos de autenticação, compute, API, persistência, storage e observabilidade para aplicações de agentes AI.

## Componentes

| Módulo | Recurso | Obrigatório |
|--------|---------|-------------|
| Cognito | User Pool + App Client | Sim |
| Lambda | Função de compute | Sim |
| API Gateway | HTTP API | Sim |
| CloudWatch Logs | Log group | Sim |
| DynamoDB | Tabela de estado/sessões | Não (default: sim) |
| S3 | Bucket para artefactos/documentos | Não (default: sim) |

## Uso

```hcl
module "ai_agent" {
  source = "../../compositions/ai-agent-stack"

  name        = "my-agent"
  environment = "dev"
  tier        = "standard"

  # Lambda
  runtime      = "python3.12"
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

## Inputs

| Nome | Descrição | Tipo | Default |
|------|-----------|------|---------|
| `name` | Prefixo para todos os recursos | `string` | — |
| `environment` | Ambiente (dev/staging/production) | `string` | — |
| `tier` | Preset tier | `string` | `"standard"` |
| `runtime` | Lambda runtime | `string` | `null` |
| `handler` | Lambda handler | `string` | `null` |
| `filename` | Caminho do pacote Lambda (.zip) | `string` | `null` |
| `s3_bucket` | Bucket S3 com o pacote Lambda | `string` | `null` |
| `s3_key` | Chave S3 do pacote Lambda | `string` | `null` |
| `image_uri` | ECR image URI (container Lambda) | `string` | `null` |
| `package_type` | Tipo de pacote: Zip ou Image | `string` | `"Zip"` |
| `api_routes` | Mapa de rotas da API. Exigem token do Cognito, salvo com `public = true` | `map(object)` | `{}` |
| `lambda_policy_statements` | Permissões extras da função. O acesso à tabela e ao bucket criados aqui já está incluído | `list(object)` | `[]` |
| `cognito_callback_urls` | URLs de callback do Cognito | `list(string)` | `["http://localhost:3000/callback"]` |
| `cognito_logout_urls` | URLs de logout do Cognito | `list(string)` | `["http://localhost:3000/logout"]` |
| `create_dynamodb` | Criar tabela DynamoDB | `bool` | `true` |
| `create_s3` | Criar bucket S3 | `bool` | `true` |
| `tags` | Tags adicionais | `map(string)` | `{}` |

## Outputs

| Nome | Descrição |
|------|-----------|
| `cognito_user_pool_id` | ID do User Pool |
| `cognito_user_pool_arn` | ARN do User Pool |
| `cognito_client_id` | ID do App Client (sensitive) |
| `api_endpoint` | URL do API Gateway |
| `lambda_function_name` | Nome da função Lambda |
| `lambda_function_arn` | ARN da função Lambda |
| `dynamodb_table_name` | Nome da tabela DynamoDB |
| `s3_bucket_name` | Nome do bucket S3 |
| `log_group_name` | Nome do log group CloudWatch |
| `config` | Configuração completa (sensitive) |
