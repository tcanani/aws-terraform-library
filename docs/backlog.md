# Backlog & Ideias

> Ideias, melhorias e features para o futuro da AWS Terraform Library.

---

## Documentacao

- [x] README para `modules/_common/naming/`
- [x] README para `modules/_common/tags/`
- [x] `docs/getting-started.md` — guia rapido para novos usuarios
- [x] `docs/tier-comparison.md` — comparativo detalhado dos tiers (incluindo novos modulos Phase 7)
- [x] `docs/architecture.md` — diagramas e explicacao da arquitetura

---

## Exemplos

### Blueprints
- [x] Exemplo `standalone-starter` — blueprint standalone-web-app com tier starter
- [x] Exemplo `standalone-standard` — blueprint standalone-web-app com tier standard
- [x] Exemplo `multi-account-standard` — blueprint multi-account-foundation

### Compositions
- [x] Exemplo de data-tier (RDS Aurora + ElastiCache + Secrets Manager)
- [x] Exemplo de container-tier (ECR + ECS Cluster + ECS Service)
- [x] Exemplo de serverless-tier (Lambda + API Gateway + DynamoDB)
- [x] Exemplo de backup-stack (Backup Vault + Plan + Cross-Region)
- [x] Exemplo de messaging-stack (SNS + SQS + EventBridge)
- [x] Exemplo de security-baseline com Security Hub e Config Rules

### Modulos individuais
- [x] Exemplo de security modules (WAF, KMS, ACM)
- [x] Exemplo de observability stack (CloudWatch Logs + Alarms + Dashboard)
- [x] Exemplo de ECS Fargate com ALB (ecs-service + alb + target-group)
- [x] Exemplo de Lambda com API Gateway (lambda + api-gateway)
- [x] Exemplo de Transit Gateway multi-VPC
- [x] Exemplo de NLB com TCP/TLS listeners
- [x] Exemplo de DynamoDB com autoscaling e global tables
- [x] Exemplo de RDS Instance (PostgreSQL standalone)
- [x] Exemplo de EFS com mount targets e access points

---

## CI/CD

- [x] Setup `.github/workflows/` com GitHub Actions
  - [x] `terraform fmt -check` em PRs (`validate-pr.yml`)
  - [x] `terraform validate` em PRs (`validate-pr.yml`, only changed modules)
  - [ ] terraform-docs check em PRs (READMEs são hand-written, padronizar antes)
  - [x] Enforce PR workflow — block direct pushes to main (`enforce-pr-workflow.yml`)
- [x] Pre-commit hooks — `.pre-commit-config.yaml` (fmt, validate)
- [x] Pipeline encadeado via `workflow_run`: Enforce PR → Validate Terraform → Publish Modules

---

## Testes

- [ ] Setup Terratest (`tests/`)
  - [ ] Testes unitarios para modulos core (VPC, SG, S3)
  - [ ] Testes unitarios para novos modulos (ECS, Lambda, DynamoDB)
  - [ ] Testes de integracao para compositions
  - [ ] Testes E2E para blueprints

---

## Features Futuras

- [x] EKS (eks-cluster + eks-node-group + eks-addons + IRSA) — implementado Phase 8
- [ ] Lambda@Edge para CloudFront
- [ ] Step Functions state machine
- [ ] Scripts utilitarios (`scripts/preset_to_tfvars.py`, `scripts/validate_config.py`)
- [ ] ec2-asg: instance_refresh.triggers option para auto-refresh em LT changes

---

## Phase 9: AI/ML & Identity

> Ref: [Multi-Agent Orchestration with Bedrock AgentCore](https://github.com/aws-solutions-library-samples/guidance-for-multi-agent-orchestration-using-bedrock-agentcore-on-aws)

### Modulos novos (servicos maduros — prontos para modularizar)

- [x] `cognito` — User pool + identity pool + JWT (auth para apps web/mobile, usado em muitos projetos)
- [x] `opensearch-serverless` — Collections para vector search (RAG/AI use cases)
- [x] `ssm-parameter` — Parameter Store (config management, simples e alta utilidade)
- [x] `bedrock-knowledge-base` — Knowledge base com data source S3 + OpenSearch (RAG)

### Modulos futuros (servicos novos — aguardar estabilizacao do provider)

- [ ] `bedrock-agentcore-runtime` — Agent runtime serverless (aguardar suporte estavel no hashicorp/aws provider)
- [ ] `bedrock-agentcore-gateway` — MCP endpoint transformation (aguardar)
- [ ] `bedrock-agentcore-memory` — Context persistence para agentes (aguardar)

### Compositions

- [x] `ai-agent-stack` — Cognito + Lambda + API Gateway + DynamoDB + S3 + CloudWatch (infra base para agentes AI)

### Exemplos

- [x] `examples/multi-agent-platform` — Arquitetura completa de multi-agent com Bedrock, usando modulos da lib para infra + recursos diretos para AgentCore

---

## Exemplos Avancados

- [x] `examples/enterprise-platform` — Exemplo enterprise multi-account usando modulos individuais da lib (multi-account, multi-region, EKS, RDS Aurora, SQS, TGW). Demonstra como usar a lib para projetos complexos com customizacao total ao inves de compositions/blueprints.

---

## Melhorias Tecnicas

- [x] Revisar e padronizar outputs `config` em todos os 52 modulos — auditado, 100% compliant
- [x] Validar que todos os modulos Phase 7 seguem exatamente o mesmo pattern dos originais — 1 bug found and fixed (ecs-service arn output)

---

## Feedback de Usuarios

<!-- Sugestoes de quem usar a biblioteca -->

---

## Nice-to-haves

- [ ] Diagramas de infraestrutura profissionais com draw.io (ícones AWS Architecture) para exemplos e blueprints
  - enterprise-platform (multi-account), standalone-web-app, multi-account-foundation
  - Exportar como SVG/PNG e incluir nos READMEs dos exemplos
  - Considerar ícones AWS 3D para versões de apresentação/portfolio

---

## Arquivo

<!-- Ideias descartadas ou ja implementadas -->

### Module Distribution — HCP Terraform Private Registry (2026-02-22)
- [x] Org `canani` no HCP Terraform + VCS conectado
- [x] 72 modulos publicados com prefixos de categoria (`module-`, `composition-`, `blueprint-`)
- [x] Auto-versioning via GitHub Actions (`publish-modules.yml`)
- [x] Dual-source strategy (main=local, registry-releases=registry)
- [x] Phase 4: Verificacao automatica de publicacao via API
- [x] Plano detalhado: `docs/module-distribution-plan.md`

### Implementado na Phase 7 (2026-02-06)
- [x] AWS Backup module (same-region) — backup-vault + backup-plan
- [x] ECS Fargate — ecr + ecs-cluster + ecs-service + vpc-endpoints
- [x] Transit Gateway para multi-account networking
- [x] Cross-region backup — backup-cross-region + backup-cross-account
- [x] Serverless (Lambda, API Gateway, DynamoDB)
- [x] Messaging (SNS, SQS, EventBridge)
- [x] Security compliance (Security Hub, Config Rules, SSO Permission Set)
- [x] Additional infrastructure (NLB, EFS, RDS Instance, Route53 Zones, IAM Role/Policy)
- [x] New compositions (container-tier, serverless-tier, backup-stack, messaging-stack)
- [x] Updated security-baseline with Security Hub + Config Rules
- [x] Updated standalone-web-app with backup + alarm SNS
- [x] Updated multi-account-foundation with SSO + Security Hub aggregation
