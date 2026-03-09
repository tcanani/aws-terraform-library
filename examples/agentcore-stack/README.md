# Exemplo: AgentCore Stack

Agente AI com memória persistente no Amazon Bedrock AgentCore.

## Recursos criados

- AgentCore Runtime (container serverless com protocolo MCP)
- AgentCore Memory (SEMANTIC strategy para extracção de conhecimento)
- IAM Roles automáticos para runtime e memory

## Uso

```bash
cp terraform.tfvars.example terraform.tfvars
# Editar terraform.tfvars com o URI do container ECR

terraform init
terraform plan
terraform apply
```

## Pré-requisitos

- Container Docker do agente publicado no ECR
- Provider AWS `>= 6.25`
