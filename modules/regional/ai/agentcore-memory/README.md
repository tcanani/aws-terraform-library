# AgentCore Memory Module

Persistência de contexto para agentes AI no Amazon Bedrock AgentCore. Permite que agentes retenham conhecimento, preferências e resumos de conversas.

## Recursos criados

- `aws_bedrockagentcore_memory` — Armazenamento de memória com expiração configurável
- `aws_bedrockagentcore_memory_strategy` — Estratégias de extração/consolidação via `for_each`
- `aws_iam_role` + `aws_iam_role_policy` — IAM role de execução (condicional)

## Uso

```hcl
module "agentcore_memory" {
  source = "../../modules/regional/ai/agentcore-memory"

  name        = "my-agent"
  environment = "production"
  tier        = "standard"
}
```

Com strategies customizadas:

```hcl
module "agentcore_memory" {
  source = "../../modules/regional/ai/agentcore-memory"

  name        = "my-agent"
  environment = "production"

  event_expiry_duration = 90
  encryption_key_arn    = module.kms.arn

  strategies = {
    semantic = {
      type        = "SEMANTIC"
      description = "Extract technical facts"
      namespaces  = ["default"]
    }
    custom_extraction = {
      type = "CUSTOM"
      configuration = {
        type = "SEMANTIC_OVERRIDE"
        extraction = {
          model_id         = "amazon.nova-lite-v1:0"
          append_to_prompt = "Focus on code patterns and architecture decisions."
        }
      }
    }
  }
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Expiry | 30 days | 30 days | 90 days | 365 days |
| Strategies | SEMANTIC | SEMANTIC + SUMMARIZATION | + USER_PREFERENCE | + USER_PREFERENCE |

## Strategy Types

| Type | Descrição | Limite |
|------|-----------|--------|
| SEMANTIC | Extrai factos e conhecimento como vector embeddings | 1 por memory |
| SUMMARIZATION | Resumo contínuo por sessão | 1 por memory |
| USER_PREFERENCE | Preferências e estilos do utilizador | 1 por memory |
| CUSTOM | Pipeline customizado com modelos próprios | Múltiplos (até 6 total) |

## Known Limitations

- **EPISODIC strategy não suportada** pelo Terraform provider (issue #45599)
- **Máximo 6 strategies** por memory
- **`encryption_key_arn` é ForceNew** — não pode ser alterado após criação
- **Requer provider `hashicorp/aws >= 6.25`**
