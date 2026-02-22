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

- [ ] Setup `.github/workflows/` com GitHub Actions
  - [ ] `terraform fmt -check` em PRs
  - [ ] `terraform validate` em PRs
  - [ ] terraform-docs auto-generation
- [ ] Pre-commit hooks (fmt, validate, docs)

---

## Testes

- [ ] Setup Terratest (`tests/`)
  - [ ] Testes unitarios para modulos core (VPC, SG, S3)
  - [ ] Testes unitarios para novos modulos (ECS, Lambda, DynamoDB)
  - [ ] Testes de integracao para compositions
  - [ ] Testes E2E para blueprints

---

## PRIORIDADE: Module Distribution — HCP Terraform Private Registry

> Plano detalhado em `docs/module-distribution-plan.md`

Migrar distribuicao de modulos de GitHub source (baixa repo inteiro) para HCP Terraform private registry (download individual + versionamento semantico).

- [x] Step 1: Criar org `canani` no HCP Terraform (free tier) + conectar GitHub VCS
- [x] Step 2: Criar manifesto `registry/modules.json` (73 entries)
- [x] Step 3: Script de registro em massa via API (`registry/register-modules.sh`)
- [x] Step 4: Atualizar compositions/blueprints (relative paths → registry sources, 12 files)
- [x] Step 5: Criar tags iniciais v1.0.0 (72 tags) + publicacao automatica
- [x] Step 6: GitHub Actions para auto-versioning (`publish-modules.yml`)
- [x] Step 7: Atualizar exemplos (26 files, 52 source lines)
- [x] Step 8: Documentacao (getting-started atualizado para registry)

**Resultado:** `source = "app.terraform.io/canani/module-vpc/aws"` com `version = "~> 1.0"`

---

## Features Futuras

- [x] EKS (eks-cluster + eks-node-group + eks-addons + IRSA) — implementado Phase 8
- [ ] Lambda@Edge para CloudFront
- [ ] Step Functions state machine
- [ ] Scripts utilitarios (`scripts/preset_to_tfvars.py`, `scripts/validate_config.py`)
- [ ] ec2-asg: instance_refresh.triggers option para auto-refresh em LT changes

---

## Melhorias Tecnicas

- [x] Revisar e padronizar outputs `config` em todos os 52 modulos — auditado, 100% compliant
- [x] Validar que todos os modulos Phase 7 seguem exatamente o mesmo pattern dos originais — 1 bug found and fixed (ecs-service arn output)

---

## Feedback de Usuarios

<!-- Sugestoes de quem usar a biblioteca -->

---

## Nice-to-haves

<!-- Coisas legais mas nao prioritarias -->

---

## Arquivo

<!-- Ideias descartadas ou ja implementadas -->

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
