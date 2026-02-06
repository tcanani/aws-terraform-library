# PRD: AWS Terraform Library

> **Status:** Complete (Phases 0-7)
> **Autor:** Thiago Canani (com Neo)
> **Data:** 2026-02-04
> **Versão:** 1.2 (atualizado 2026-02-06)

---

## 1. Visao Geral

### 1.1 Problema

**Quem tem esse problema?**
- Desenvolvedores e times DevOps que precisam provisionar infraestrutura AWS
- Consultores que repetem configuracoes similares para diferentes clientes
- Startups e empresas que querem infraestrutura production-ready sem reinventar a roda

**Qual a dor/frustracao?**
- Criar infraestrutura AWS do zero e repetitivo e propenso a erros
- Configuracoes de seguranca sao frequentemente esquecidas ou mal implementadas
- Dificuldade em escalar de MVP para producao sem reescrever tudo
- Falta de flexibilidade: ou e muito simples (inseguro) ou muito complexo (caro)

**Como resolvem hoje?**
- Copiam codigo de projetos anteriores (drift, inconsistencias)
- Usam modulos publicos genericos (falta customizacao)
- Criam do zero a cada projeto (tempo, erros)

**Custo de nao resolver?**
- Tempo perdido em cada novo projeto
- Vulnerabilidades de seguranca por configuracao incorreta
- Custos AWS maiores que o necessario por falta de otimizacao
- Dificuldade de manutencao e updates

### 1.2 Solucao Proposta

**AWS Terraform Library** e uma biblioteca modular de Infrastructure as Code que permite provisionar infraestrutura AWS completa, segura e otimizada atraves de configuracoes flexiveis.

A biblioteca oferece tres niveis de abstracao:
1. **Modules** - Blocos atomicos reutilizaveis (VPC, RDS, etc)
2. **Compositions** - Combinacoes pre-configuradas de modulos
3. **Blueprints** - Arquiteturas completas prontas para deploy

O diferencial e o sistema de **Tiers** (Starter/Standard/Enterprise) que permite escolher o nivel de robustez e custo, com possibilidade de customizacao granular de cada feature.

Suporta dois modos de deployment:
- **Standalone** - Conta AWS unica (startups, projetos menores)
- **Multi-Account** - AWS Organizations com separacao de ambientes (empresas)

### 1.3 Metricas de Sucesso

| Objetivo | Metrica | Meta | Prazo |
|----------|---------|------|-------|
| Adocao | Projetos usando a biblioteca | 3 projetos | 3 meses |
| Velocidade | Tempo para provisionar infra completa | < 2 horas | MVP |
| Qualidade | Zero vulnerabilidades criticas | 100% | Sempre |
| Custo | Reducao vs setup manual | -50% tempo | 6 meses |

---

## 2. Contexto

### 2.1 Background

Este projeto nasceu da analise do repositorio **KTO-Platform**, uma implementacao Terraform para AWS multi-account criada para 56Bit. O KTO-Platform demonstrou a viabilidade do modelo, mas:
- Esta desatualizado (AWS Provider 4.x, Terraform 1.3)
- Nao e facilmente reutilizavel
- Falta flexibilidade de configuracao

A nova biblioteca incorpora os aprendizados do KTO-Platform com:
- Versoes mais recentes (Terraform 1.14+, AWS Provider 6.x)
- Arquitetura modular e reutilizavel
- Sistema de tiers para diferentes necessidades

### 2.2 Stakeholders

| Papel | Nome/Time | Responsabilidade |
|-------|-----------|------------------|
| Product Owner | Thiago Canani | Decisoes de produto e priorizacao |
| Tech Lead | Neo (Arquiteto) | Decisoes tecnicas e arquitetura |
| QA | (A definir) | Testes e validacao |

### 2.3 Escopo

**Incluso (MVP):**
- [x] Modulos core: VPC, NAT, Security Groups, KMS
- [x] Compute: EC2 + ASG, Launch Template
- [x] Load Balancing: ALB, Target Groups
- [x] Data: RDS Aurora, ElastiCache Redis
- [x] Storage: S3 com encryption
- [x] CDN: CloudFront + WAF
- [x] Secrets: Secrets Manager
- [x] Observability: CloudWatch Logs, Alarms, Dashboards
- [x] Backup: AWS Backup (vault, plan, cross-region, cross-account) — Phase 7
- [x] Account baseline: IAM roles, GuardDuty, CloudTrail
- [x] Presets: Starter, Standard, Enterprise
- [x] Modos: Standalone e Multi-Account
- [x] Documentacao: terraform-docs + manual

**Incluso (Post-MVP):**
- [x] Multi-region com failover (Enterprise) — Phase 6
- [x] ECS Fargate (ECR, ECS Cluster, ECS Service, VPC Endpoints) — Phase 7
- [x] Transit Gateway para multi-account — Phase 7
- [x] Cross-region backup — Phase 7
- [x] Serverless (Lambda, API Gateway, DynamoDB) — Phase 7
- [x] Messaging (SNS, SQS, EventBridge) — Phase 7
- [x] Security compliance (Security Hub, Config Rules, SSO) — Phase 7
- [x] Additional infrastructure (NLB, EFS, RDS Instance, Route53 Zones) — Phase 7
- [ ] Lambda@Edge para CloudFront
- [ ] GitHub Actions workflows prontos

**Fora do escopo:**
- EKS/Kubernetes (complexidade, no backlog para futuro)
- Servicos especificos (MSK, OpenSearch, etc - podem ser adicionados depois)
- Multi-cloud (Azure, GCP)
- Terragrunt (manter simplicidade)

---

## 3. Usuarios

### Persona Principal: DevOps Engineer

- **Quem:** Engenheiro DevOps ou desenvolvedor full-stack que precisa configurar infraestrutura AWS
- **Objetivo:** Provisionar infraestrutura segura e escalavel rapidamente
- **Frustracao:** Perder tempo com configuracoes repetitivas, preocupacao com seguranca, custos inesperados
- **Contexto:** Novo projeto, migracao, ou upgrade de infraestrutura existente

### Persona Secundaria: Consultor/Freelancer

- **Quem:** Consultor que atende multiplos clientes com necessidades similares
- **Objetivo:** Entregar infraestrutura consistente e de qualidade para diferentes clientes
- **Frustracao:** Manter multiplas versoes de codigo similar, garantir padrao de qualidade
- **Contexto:** Projetos de consultoria, setup inicial para clientes

---

## 4. Requisitos Funcionais

### 4.1 User Stories

#### US-001: Deploy Standalone Basico
```
Como DevOps Engineer,
Quero provisionar uma infraestrutura web completa em uma unica conta AWS,
Para ter minha aplicacao rodando em producao rapidamente.

Criterios de aceite:
- [ ] VPC com subnets publicas e privadas criada
- [ ] EC2 com Auto Scaling configurado
- [ ] ALB com HTTPS funcionando
- [ ] RDS Aurora acessivel pela aplicacao
- [ ] S3 para assets com CloudFront
- [ ] Todos recursos com encryption
- [ ] Tempo total < 30 minutos
```

#### US-002: Escolher Tier
```
Como DevOps Engineer,
Quero escolher entre diferentes niveis de robustez (Starter/Standard/Enterprise),
Para balancear custo e disponibilidade conforme minha necessidade.

Criterios de aceite:
- [ ] Starter: ~$200/mes, single-AZ, sem WAF
- [ ] Standard: ~$650/mes, multi-AZ, WAF basico
- [ ] Enterprise: ~$2000/mes, multi-AZ, WAF completo, DR
- [ ] Documentacao clara das diferencas
```

#### US-003: Customizacao Granular
```
Como DevOps Engineer experiente,
Quero customizar features individuais independente do tier escolhido,
Para ter controle total sobre minha infraestrutura.

Criterios de aceite:
- [ ] Posso usar tier como base e fazer overrides
- [ ] Posso ignorar tiers e configurar tudo manualmente
- [ ] Validacoes alertam sobre combinacoes problematicas
- [ ] Documentacao de cada variavel disponivel
```

#### US-004: Multi-Account Setup
```
Como DevOps Engineer em empresa,
Quero configurar AWS Organizations com contas separadas,
Para ter isolamento entre ambientes e melhor governanca.

Criterios de aceite:
- [ ] Master account com Organizations configurado
- [ ] Security account com GuardDuty, CloudTrail, Config
- [ ] Shared account com recursos compartilhados
- [ ] Workload accounts (dev/staging/prod) isoladas
- [ ] Cross-account roles funcionando
```

#### US-005: Documentacao Auto-Gerada
```
Como DevOps Engineer,
Quero documentacao atualizada automaticamente,
Para nao precisar manter docs manualmente.

Criterios de aceite:
- [ ] terraform-docs gera README para cada modulo
- [ ] Exemplos de uso em cada modulo
- [ ] Diagrama de arquitetura atualizado
```

### 4.2 Fluxo Principal (Standalone)

```
1. Usuario clona repositorio
2. Copia example para seu projeto
3. Edita terraform.tfvars com suas configuracoes
   - Escolhe tier (starter/standard/enterprise)
   - Define regiao, nome do projeto, dominio
   - Customiza features se necessario
4. Roda `terraform init`
5. Roda `terraform plan` - revisa mudancas
6. Roda `terraform apply` - provisiona
7. Recebe outputs (URLs, endpoints, etc)
8. Configura aplicacao com outputs
```

### 4.3 Fluxo Multi-Account

```
1. Usuario provisiona Master Account primeiro
   - AWS Organizations
   - SCPs basicas
2. Cria contas via Organizations (ou importa existentes)
3. Provisiona Security Account
   - GuardDuty, CloudTrail, Config
4. Provisiona Shared Account
   - Transit Gateway, Route53, Backup Vault
5. Provisiona Workload Accounts (dev/staging/prod)
   - Usa mesmos modulos do standalone
   - Conecta via Transit Gateway
```

---

## 5. Requisitos Nao-Funcionais

### Performance
| Metrica | Requisito |
|---------|-----------|
| Terraform plan | < 2 minutos |
| Terraform apply (inicial) | < 30 minutos |
| Terraform apply (incremental) | < 5 minutos |

### Seguranca
- [ ] Encryption at rest: Todos recursos com KMS
- [ ] Encryption in transit: TLS 1.2+ obrigatorio
- [ ] IAM: Least privilege por padrao
- [ ] Secrets: Nunca em codigo, sempre Secrets Manager
- [ ] Network: Private subnets para dados, Security Groups restritivos
- [ ] Audit: CloudTrail habilitado por padrao
- [ ] Compliance: Configuracoes alinhadas com CIS Benchmarks

### Escalabilidade
- Suportar de 1 a 100+ instancias EC2
- RDS Aurora Serverless v2 escala automaticamente
- Auto Scaling policies pre-configuradas

### Manutenibilidade
- Modulos versionados semanticamente
- Changelog em cada release
- Upgrade guides para breaking changes
- Testes automatizados (terratest ou similar)

---

## 6. Arquitetura

### 6.1 Estrutura de Diretorios

```
aws-terraform-library/
|
+-- modules/                          # 52 modulos atomicos
|   +-- _common/                      # Utilitarios (naming, tags)
|   +-- global/                       # Recursos globais (IAM, Route53, CloudFront, SSO)
|   +-- regional/                     # Recursos regionais (VPC, EC2, ECS, RDS, Lambda, etc)
|   +-- cross-region/                 # Replicacao (S3 CRR, RDS replica, Backup)
|
+-- compositions/                     # 8 combinacoes de modulos
|   +-- network-stack/                # VPC + NAT + Security Groups
|   +-- web-tier/                     # ALB + Target Group + EC2 ASG
|   +-- data-tier/                    # RDS Aurora + ElastiCache + Secrets Manager
|   +-- security-baseline/            # Account Baseline + GuardDuty + CloudTrail + Security Hub + Config
|   +-- container-tier/               # ECR + ECS Cluster + ECS Service + VPC Endpoints
|   +-- serverless-tier/              # Lambda + API Gateway + DynamoDB
|   +-- backup-stack/                 # Backup Vault + Plan + Cross-Region
|   +-- messaging-stack/              # SNS + SQS + EventBridge
|
+-- blueprints/                       # 2 arquiteturas completas
|   +-- standalone-web-app/           # Network + Web + Data + Observability + Backup
|   +-- multi-account-foundation/     # Organizations + Security + SSO + Security Hub
|
+-- presets/                          # Configuracoes de tier
|   +-- starter.yaml
|   +-- standard.yaml
|   +-- enterprise.yaml
|
+-- examples/                         # Exemplos de uso
|   +-- vpc-basic/
|   +-- network-stack/
|
+-- docs/                             # Documentacao
|   +-- prd.md
|   +-- backlog.md
|
+-- tests/                            # Testes automatizados (planejado)
```

### 6.2 Diagrama - Standalone Standard

```
                         Internet
                            |
                      Route53 (DNS)
                            |
                    +-------+-------+
                    |               |
              CloudFront        (direct)
              + WAF                 |
                    |               |
              +-----+-----+         |
              |           |         |
           S3 Assets      +---------+
                                    |
                              +-----+-----+
                              |    ALB    |
                              |  + WAF    |
                              +-----+-----+
                                    |
                    +---------------+---------------+
                    |               |               |
              +-----+-----+   +-----+-----+   +-----+-----+
              |   EC2     |   |   EC2     |   |   EC2     |
              |  AZ-1a    |   |  AZ-1b    |   |  AZ-1c    |
              +-----------+   +-----------+   +-----------+
                    |               |               |
                    +---------------+---------------+
                                    |
                    +---------------+---------------+
                    |                               |
              +-----+-----+                   +-----+-----+
              |   Aurora  |                   |   Redis   |
              | (Primary) |                   |   (HA)    |
              |  + Replica|                   +-----------+
              +-----------+

              [Private Subnets - Encrypted - Multi-AZ]
```

### 6.3 Stack Tecnico

| Camada | Tecnologia | Versao | Justificativa |
|--------|------------|--------|---------------|
| IaC | Terraform | >= 1.14.0 | Mais recente, novas features |
| Provider | AWS | >= 6.0, < 7.0 | Multi-region melhorado |
| Provider | Helm | >= 3.0 | Para EKS futuro |
| State | S3 + DynamoDB | - | Padrao AWS, lock nativo |
| Docs | terraform-docs | latest | Auto-geracao |
| CI | GitHub Actions | - | Integracao natural |

### 6.4 Versoes e Constraints

```hcl
terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = ">= 2.0"
    }
  }
}
```

---

## 7. Tiers - Detalhamento

### 7.1 Comparativo

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| **Custo estimado** | ~$200/mes | ~$650/mes | ~$2000/mes |
| **VPC AZs** | 2 | 3 | 3 |
| **NAT Gateway** | 1 (shared) | 2 (HA) | 3 (per-AZ) |
| **EC2 ASG** | 1-2 | 2-6 | 3-10+ |
| **RDS** | Single-AZ | Multi-AZ | Multi-AZ + Replica |
| **Redis** | 1 node | 2 nodes (HA) | Cluster mode |
| **WAF** | Nao | Managed rules | Full + Bot Control |
| **Backup retention** | 7 dias | 30 dias | 90 dias |
| **Multi-region** | Nao | Nao | Sim (failover) |
| **SLA target** | 99% | 99.9% | 99.99% |

### 7.2 Customizacao

Usuarios podem:
1. Escolher um tier e aceitar defaults
2. Escolher um tier e fazer overrides especificos
3. Nao usar tier e configurar tudo manualmente

Exemplo de override:
```hcl
tier = "starter"  # Base economica

# Mas quero Multi-AZ no banco (upgrade pontual)
rds_multi_az = true

# E WAF basico
enable_waf = true
```

---

## 8. Lancamento

### Fases

| Fase | Escopo | Status |
|------|--------|--------|
| **Phase 0** | Foundation (convencoes, setup, _common) | Completo |
| **Phase 1** | Core Modules (VPC, NAT, KMS, SG, EC2, ALB) | Completo |
| **Phase 2** | Data + Storage (RDS, Redis, S3, Secrets) | Completo |
| **Phase 3** | Edge + Security (CloudFront, WAF, ACM) + Observability | Completo |
| **Phase 4** | Compositions + Blueprints + Presets | Completo |
| **Phase 5** | Multi-Account (Organizations, GuardDuty, CloudTrail) | Completo |
| **Phase 6** | Multi-Region / Cross-Region (Enterprise) | Completo |
| **Phase 7** | Enterprise Readiness (24 modules, 4 compositions, updates) | Completo |

### Rollback

- Terraform state permite rollback de qualquer mudanca
- Versionamento semantico dos modulos
- Upgrade guides para breaking changes

---

## 9. Riscos

| Risco | Prob. | Impacto | Mitigacao |
|-------|-------|---------|-----------|
| Complexidade excessiva | Media | Alto | Comecar com subset, expandir gradualmente |
| Breaking changes AWS Provider | Media | Medio | Pinning de versao, testes antes de upgrade |
| Falta de testes | Alta | Alto | Implementar terratest desde o inicio |
| Documentacao desatualizada | Media | Medio | terraform-docs automatico + CI |
| Escopo creep | Alta | Alto | PRD como norte, resistir feature creep |

---

## 10. Timeline

```
Phase 0: Foundation                    [1 semana]
+-- Convencoes de codigo
+-- Setup repositorio + CI
+-- Modulo _common (tags, naming)
+-- Documentacao de arquitetura

Phase 1: Core Modules                  [2 semanas]
+-- networking/vpc
+-- networking/nat
+-- security/kms
+-- security/security-group
+-- compute/ec2-asg
+-- load-balancing/alb
+-- load-balancing/target-group

Phase 2: Data + Storage                [1 semana]
+-- data/rds-aurora
+-- data/elasticache-redis
+-- storage/s3-bucket
+-- secrets/secrets-manager

Phase 3: Edge + Security               [1 semana]
+-- cdn/cloudfront-alb
+-- security/waf
+-- security/acm
+-- observability/cloudwatch-*

Phase 4: Compositions + Blueprints     [1 semana]
+-- network-stack
+-- web-tier
+-- data-tier
+-- standalone-web-app blueprint
+-- Presets (starter/standard/enterprise)

Phase 5: Multi-Account                 [2 semanas]
+-- account/organization
+-- account/account-baseline
+-- account/guardduty
+-- account/cloudtrail
+-- multi-account-foundation blueprint

Phase 6: Multi-Region (Enterprise)     [2 semanas]
+-- cross-region/*
+-- route53-failover
+-- Testes de failover

Phase 7: Enterprise Readiness          [1 semana]
+-- IAM (iam-role, iam-policy, sso-permission-set)
+-- Messaging (sns-topic, sqs-queue, eventbridge)
+-- Backup (backup-vault, backup-plan, backup-cross-region, backup-cross-account)
+-- DNS (route53-zones)
+-- Containers (ecr, ecs-cluster, ecs-service, vpc-endpoints)
+-- Networking (transit-gateway, nlb)
+-- Serverless (lambda, api-gateway, dynamodb, rds-instance)
+-- Storage + Security (efs, security-hub, config-rules)
+-- Compositions (container-tier, serverless-tier, backup-stack, messaging-stack)
+-- Updates (security-baseline, standalone-web-app, multi-account-foundation, presets)

Total estimado: 11-12 semanas
```

---

## 11. Perguntas em Aberto

- [x] Terraform version? **>= 1.14.0**
- [x] Provider pinning? **Range (>= 6.0, < 7.0)**
- [x] Terragrunt? **Nao**
- [x] State backend? **S3 + DynamoDB**
- [x] Documentacao? **Auto + Manual**
- [x] EC2 vs ECS? **Ambos suportados (EC2 ASG + ECS Fargate)**
- [x] Multi-region? **Enterprise tier only**
- [x] Nome do projeto/repositorio? **aws-terraform-library**
- [x] Licenca? **Proprietaria (Copyright 2026 Thiago Canani)**
- [ ] Publicar como open-source?

---

## 12. Referencias

- **KTO-Platform**: Repositorio base de referencia (`/Users/thiagocanani/Projetos/GitHub/kto-platform`)
- **AWS Well-Architected Framework**: Principios de arquitetura
- **Terraform AWS Modules**: Patterns de modulos publicos
- **CIS AWS Benchmarks**: Baseline de seguranca

---

## Changelog

| Versao | Data | Autor | Mudancas |
|--------|------|-------|----------|
| 1.0 | 2026-02-04 | Thiago + Neo | Versao inicial |
| 1.1 | 2026-02-06 | Thiago | Status atualizado: all phases complete, scope checkboxes, directory tree, open questions |
| 1.2 | 2026-02-06 | Thiago | Phase 7 complete: 24 new modules, 4 new compositions, blueprint/preset updates. Total: 52 modules, 8 compositions |

---

## Decisoes Tecnicas

| Decisao | Opcoes Consideradas | Escolha | Justificativa |
|---------|---------------------|---------|---------------|
| Terraform version | 1.3+ / 1.9+ / 1.14+ | 1.14+ | Mais recente, comecando do zero |
| AWS Provider | 5.x / 6.x | 6.x (range) | Multi-region melhorado, features novas |
| Terragrunt | Sim / Nao | Nao | Manter simplicidade, menos dependencias |
| State backend | S3+DDB / TF Cloud / Spacelift | S3+DDB | Padrao, sem vendor lock-in |
| Compute default | EC2 / ECS Fargate | Both | EC2 ASG para VMs, ECS Fargate para containers, Lambda para serverless |
| Multi-region | Todos tiers / Enterprise only | Enterprise | Complexidade justificada so em HA critica |
