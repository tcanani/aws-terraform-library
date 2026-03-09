# Backlog — AWS Terraform Library

> Ideias, melhorias e features para o futuro da AWS Terraform Library.

## Alta prioridade

- [ ] **Exemplo WordPress HA** — Criar `examples/wordpress-ha` com dois tiers: starter (EC2 + RDS single) e standard (ASG + RDS Multi-AZ + EFS + CloudFront + WAF). Caso de uso clássico. Ver `docs/handoff-wordpress-concertacao.md`
- [ ] **Assessment Concertação Amazônia** — Analisar infra AWS actual de produção do cliente Bureau-IT, propor gestão via Terraform com módulos da lib, e roadmap de evolução (ASG, backup, WAF, monitoring). Caso real para portfolio. Ver `docs/handoff-wordpress-concertacao.md`
- [ ] **terraform-docs check** — READMEs são hand-written, padronizar antes de adicionar ao CI
- [ ] **Terratest para novos módulos** — Testes unitários para ECS, Lambda, DynamoDB

## Média prioridade

- [ ] **Testes de integração para compositions** — Validar compositions completas
- [ ] **Testes E2E para blueprints** — Validar blueprints end-to-end
- [ ] **ec2-asg instance_refresh** — Opção `instance_refresh.triggers` para auto-refresh em LT changes
- [ ] **bedrock-agentcore-runtime** — Agent runtime serverless (aguardar suporte estável no hashicorp/aws provider)
- [ ] **bedrock-agentcore-gateway** — MCP endpoint transformation (aguardar estabilização do provider)
- [ ] **bedrock-agentcore-memory** — Context persistence para agentes (aguardar estabilização do provider)

> Ref Bedrock AgentCore: [Multi-Agent Orchestration with Bedrock AgentCore](https://github.com/aws-solutions-library-samples/guidance-for-multi-agent-orchestration-using-bedrock-agentcore-on-aws)

## Baixa prioridade

- [ ] **Diagramas de infraestrutura com draw.io** — Ícones AWS Architecture para exemplos e blueprints (enterprise-platform, standalone-web-app, multi-account-foundation). Exportar como SVG/PNG para READMEs. Considerar ícones AWS 3D para apresentação/portfolio.
- [ ] **Scripts utilitários** — `scripts/preset_to_tfvars.py`, `scripts/validate_config.py` — provavelmente redundante com o sistema de tiers via locals.tf

## Concluído

### Documentação

- [x] **README para `modules/_common/naming/`**
- [x] **README para `modules/_common/tags/`**
- [x] **`docs/getting-started.md`** — guia rápido para novos usuários
- [x] **`docs/tier-comparison.md`** — comparativo detalhado dos tiers (incluindo módulos Phase 7)
- [x] **`docs/architecture.md`** — diagramas e explicação da arquitetura

### Exemplos — Blueprints

- [x] **Exemplo `standalone-starter`** — blueprint standalone-web-app com tier starter
- [x] **Exemplo `standalone-standard`** — blueprint standalone-web-app com tier standard
- [x] **Exemplo `multi-account-standard`** — blueprint multi-account-foundation

### Exemplos — Compositions

- [x] **Exemplo data-tier** — RDS Aurora + ElastiCache + Secrets Manager
- [x] **Exemplo container-tier** — ECR + ECS Cluster + ECS Service
- [x] **Exemplo serverless-tier** — Lambda + API Gateway + DynamoDB
- [x] **Exemplo backup-stack** — Backup Vault + Plan + Cross-Region
- [x] **Exemplo messaging-stack** — SNS + SQS + EventBridge
- [x] **Exemplo security-baseline** — Security Hub e Config Rules

### Exemplos — Módulos individuais

- [x] **Exemplo security modules** — WAF, KMS, ACM
- [x] **Exemplo observability stack** — CloudWatch Logs + Alarms + Dashboard
- [x] **Exemplo ECS Fargate com ALB** — ecs-service + alb + target-group
- [x] **Exemplo Lambda com API Gateway** — lambda + api-gateway
- [x] **Exemplo Transit Gateway multi-VPC**
- [x] **Exemplo NLB** — TCP/TLS listeners
- [x] **Exemplo DynamoDB** — autoscaling e global tables
- [x] **Exemplo RDS Instance** — PostgreSQL standalone
- [x] **Exemplo EFS** — mount targets e access points

### Exemplos avançados

- [x] **`examples/enterprise-platform`** — Exemplo enterprise multi-account usando módulos individuais da lib (multi-account, multi-region, EKS, RDS Aurora, SQS, TGW). Demonstra como usar a lib para projetos complexos com customização total ao invés de compositions/blueprints.
- [x] **`examples/multi-agent-platform`** — Arquitetura completa de multi-agent com Bedrock, usando módulos da lib para infra + recursos diretos para AgentCore

### CI/CD

- [x] **Setup GitHub Actions** — `.github/workflows/`
  - [x] `validate-pr.yml` — feedback rápido em PRs (fmt + validate changed modules)
  - [x] `ci.yml` — pipeline encadeado no main: enforce-pr → fmt → validate → publish
- [x] **Pre-commit hooks** — `.pre-commit-config.yaml` (fmt, validate)

### Testes

- [x] **Setup Terratest** — `tests/` com 5 módulos gratuitos (VPC, SG, S3, IAM Role, SSM Parameter)

### Features

- [x] **EKS** — eks-cluster + eks-node-group + eks-addons + IRSA — Phase 8
- [x] **Lambda@Edge para CloudFront**
- [x] **Step Functions state machine**

### Phase 9: AI/ML & Identity — Módulos

- [x] **`cognito`** — User pool + identity pool + JWT (auth para apps web/mobile)
- [x] **`opensearch-serverless`** — Collections para vector search (RAG/AI use cases)
- [x] **`ssm-parameter`** — Parameter Store (config management)
- [x] **`bedrock-knowledge-base`** — Knowledge base com data source S3 + OpenSearch (RAG)
- [x] **`ai-agent-stack` (composition)** — Cognito + Lambda + API Gateway + DynamoDB + S3 + CloudWatch (infra base para agentes AI)

### Melhorias técnicas

- [x] **Revisar outputs `config` em todos os 52 módulos** — auditado, 100% compliant
- [x] **Validar módulos Phase 7** — seguem exatamente o mesmo pattern dos originais — 1 bug corrigido (ecs-service arn output)

### Module Distribution — HCP Terraform Private Registry (2026-02-22)

- [x] **Org `canani` no HCP Terraform** — VCS conectado
- [x] **72 módulos publicados** — prefixos de categoria (`module-`, `composition-`, `blueprint-`)
- [x] **Auto-versioning via GitHub Actions** — `publish-modules.yml`
- [x] **Dual-source strategy** — main=local, registry-releases=registry
- [x] **Phase 4: verificação automática de publicação** — via API
- [x] **Plano detalhado** — `docs/module-distribution-plan.md`

### Phase 7 (2026-02-06)

- [x] **AWS Backup module** — backup-vault + backup-plan (same-region)
- [x] **ECS Fargate** — ecr + ecs-cluster + ecs-service + vpc-endpoints
- [x] **Transit Gateway** — multi-account networking
- [x] **Cross-region backup** — backup-cross-region + backup-cross-account
- [x] **Serverless** — Lambda, API Gateway, DynamoDB
- [x] **Messaging** — SNS, SQS, EventBridge
- [x] **Security compliance** — Security Hub, Config Rules, SSO Permission Set
- [x] **Additional infrastructure** — NLB, EFS, RDS Instance, Route53 Zones, IAM Role/Policy
- [x] **Novas compositions** — container-tier, serverless-tier, backup-stack, messaging-stack
- [x] **Updated security-baseline** — Security Hub + Config Rules
- [x] **Updated standalone-web-app** — backup + alarm SNS
- [x] **Updated multi-account-foundation** — SSO + Security Hub aggregation
