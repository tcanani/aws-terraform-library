# Testes de Infraestrutura — Terratest

Testes automatizados que validam os módulos Terraform criando recursos reais na AWS e verificando os outputs.

## Pre-requisitos

- [Go](https://go.dev/) >= 1.22
- [Terraform](https://www.terraform.io/) >= 1.14.0
- Credenciais de uma conta AWS de testes, por profile (`AWS_PROFILE`) ou variáveis de ambiente

> **Atenção:** os testes criam e destroem recursos reais. Sem `AWS_PROFILE`, eles usam a credencial padrão da máquina, que pode ser a de produção. Informe sempre o profile de testes.

## Como executar

### Todos os testes

```bash
cd tests
AWS_PROFILE=<seu-profile> go test -v -timeout 30m ./...
```

### Teste individual

```bash
# VPC
AWS_PROFILE=<seu-profile> go test -v -run TestVPC -timeout 10m ./...

# Security Group
AWS_PROFILE=<seu-profile> go test -v -run TestSecurityGroup -timeout 10m ./...

# S3 Bucket
AWS_PROFILE=<seu-profile> go test -v -run TestS3Bucket -timeout 10m ./...

# IAM Role
AWS_PROFILE=<seu-profile> go test -v -run TestIAMRole -timeout 10m ./...

# SSM Parameter
AWS_PROFILE=<seu-profile> go test -v -run TestSSMParameter -timeout 10m ./...

# IAM Policy
AWS_PROFILE=<seu-profile> go test -v -run TestIAMPolicy -timeout 10m ./...

# CloudWatch Logs
AWS_PROFILE=<seu-profile> go test -v -run TestCloudWatchLogs -timeout 10m ./...

# SNS Topic
AWS_PROFILE=<seu-profile> go test -v -run TestSNSTopic -timeout 10m ./...

# SQS Queue
AWS_PROFILE=<seu-profile> go test -v -run TestSQSQueue -timeout 10m ./...

# DynamoDB
AWS_PROFILE=<seu-profile> go test -v -run TestDynamoDB -timeout 10m ./...
```

## O que cada teste faz

| Teste | Modulo | Recursos criados | Custo |
|-------|--------|------------------|-------|
| `TestVPC` | `networking/vpc` | VPC, subnets, route tables, IGW | Gratuito |
| `TestSecurityGroup` | `security/security-group` | VPC + Security Group (type=app, port 80) | Gratuito |
| `TestS3Bucket` | `storage/s3-bucket` | S3 bucket (tier starter, encryption, versioning) | ~Gratuito |
| `TestIAMRole` | `iam/iam-role` | IAM Role (trust policy Lambda) | Gratuito |
| `TestSSMParameter` | `security/ssm-parameter` | SSM Parameter (String) | Gratuito |
| `TestIAMPolicy` | `iam/iam-policy` | IAM Policy (S3 GetObject) | Gratuito |
| `TestCloudWatchLogs` | `observability/cloudwatch-logs` | CloudWatch Log Group | Gratuito |
| `TestSNSTopic` | `messaging/sns-topic` | SNS Topic | Gratuito |
| `TestSQSQueue` | `messaging/sqs-queue` | SQS Queue | Gratuito |
| `TestDynamoDB` | `data/dynamodb` | DynamoDB Table (on-demand) | Gratuito |

Todos os testes executam o ciclo completo: `init` → `apply` → validar outputs → `destroy`.

## Notas

- Os testes criam recursos reais na AWS — certifique-se de que o `destroy` executou corretamente
- Cada teste usa nomes unicos com timestamp para evitar colisoes entre execucoes paralelas
- O timeout padrao de 30 minutos e suficiente para todos os testes em paralelo
- Se um teste falhar no meio, recursos podem ficar orphaned — verifique a conta manualmente
