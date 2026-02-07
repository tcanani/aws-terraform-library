# AWS Terraform Library

> Biblioteca modular de Infrastructure as Code para AWS com sistema de tiers e suporte a standalone/multi-account.

## Contexto

**Origem:** Validado via claude-workspace em 2026-02-04
**PRD:** `docs/prd.md`
**Status:** Completo (Phases 0-6)

### Problema que resolve

Criar infraestrutura AWS do zero é repetitivo, propenso a erros de segurança, e difícil de escalar. Esta biblioteca oferece módulos pré-configurados com diferentes níveis de robustez (tiers) para atender desde MVPs até enterprise.

### Público-alvo

- DevOps Engineers que precisam provisionar infra AWS
- Consultores que atendem múltiplos clientes
- Times que querem infraestrutura production-ready sem reinventar a roda

---

## Arquitetura

### Stack

| Componente | Tecnologia | Versão |
|------------|------------|--------|
| IaC | Terraform | >= 1.14.0 |
| Provider AWS | hashicorp/aws | >= 6.0, < 7.0 |
| State Backend | S3 + DynamoDB | - |
| Docs | terraform-docs | latest |
| CI/CD | GitHub Actions | - |

### Estrutura

```
aws-terraform-library/
|
+-- modules/                    # Módulos atômicos
|   +-- global/                 # Recursos globais (IAM, Route53, CloudFront)
|   +-- regional/               # Recursos regionais (VPC, EC2, RDS)
|   +-- cross-region/           # Replicação cross-region
|
+-- compositions/               # Combinações de módulos
|   +-- network-stack/
|   +-- web-tier/
|   +-- data-tier/
|
+-- blueprints/                 # Arquiteturas completas
|   +-- standalone-web-app/
|   +-- multi-account-foundation/
|
+-- presets/                    # Configurações de tier
|   +-- starter.yaml
|   +-- standard.yaml
|   +-- enterprise.yaml
|
+-- examples/                   # Exemplos de uso
+-- docs/                       # Documentação
+-- tests/                      # Testes (terratest)
```

### Sistema de Tiers

| Tier | Custo | HA | WAF | Multi-Region |
|------|-------|-----|-----|--------------|
| Starter | ~$200/mês | Single-AZ | Não | Não |
| Standard | ~$650/mês | Multi-AZ | Básico | Não |
| Enterprise | ~$2000/mês | Multi-AZ | Completo | Sim |

Usuários podem escolher um tier ou customizar features individualmente.

### Account Modes

- **Standalone:** Tudo em uma conta AWS (startups, projetos menores)
- **Multi-Account:** AWS Organizations com contas separadas (empresas)

---

## Convenções

### Código Terraform

- **Versão:** Terraform >= 1.14.0
- **Formato:** `terraform fmt` obrigatório
- **Validação:** `terraform validate` deve passar
- **Naming:** snake_case para resources e variables
- **Commits:** Mensagens em inglês, descritivas
- **Branches:** `feature/nome`, `fix/nome`

### Estrutura de Módulo

```
modules/regional/networking/vpc/
+-- main.tf           # Recursos principais
+-- variables.tf      # Inputs (com defaults para tiers)
+-- outputs.tf        # Outputs padronizados
+-- versions.tf       # Constraints de versão
+-- locals.tf         # Lógica de tier/customização
+-- README.md         # Gerado por terraform-docs
```

### Variáveis Obrigatórias em Todo Módulo

```hcl
variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name (dev/staging/production)"
  type        = string
}

variable "tier" {
  description = "Preset tier (starter/standard/enterprise) or null for custom"
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
```

### Outputs Obrigatórios em Todo Módulo

```hcl
output "id" { }
output "arn" { }
output "name" { }
```

---

## Comportamentos Automáticos

Durante o desenvolvimento, o Claude deve:

### Ao criar módulos:
- Seguir estrutura padrão (main.tf, variables.tf, outputs.tf, versions.tf)
- Incluir suporte a tiers via locals
- Documentar todas as variáveis
- Criar exemplo de uso

### Ao modificar módulos existentes:
- Manter backward compatibility quando possível
- Se breaking change, documentar em CHANGELOG
- Atualizar README via terraform-docs

### Ao identificar padrão reutilizável:
- Extrair para módulo separado
- Considerar se é global, regional, ou cross-region

### Ao tomar decisões técnicas:
- Registrar em "Decisões Técnicas" abaixo
- Considerar impacto nos três tiers

---

## Especialistas (Skills Globais)

Os especialistas do workspace estão disponíveis como **skills globais** — funcionam aqui sem configuração adicional.

| Comando | Quando usar neste projeto |
|---------|--------------------------|
| `/neo [tema]` | Decisões de arquitetura Terraform, patterns de módulos, trade-offs |
| `/xavier [tema]` | Aprender conceitos Terraform/HCL, entender patterns AWS |
| `/morpheus [tema]` | Revalidar escopo, questionar premissas do sistema de tiers |
| `/alfred [tema]` | Custos reais dos tiers, pricing para clientes |
| `/draper [tema]` | Posicionamento da biblioteca, documentação de marketing |

### Gatilhos — quando sugerir especialistas

| Situação detectada | Ação |
|--------------------|------|
| Dúvida sobre pattern Terraform ou design de módulo | → Sugerir `/neo` |
| Quer entender conceito HCL, AWS, ou IaC | → Sugerir `/xavier` |
| Questiona escopo ou premissas dos tiers | → Sugerir `/morpheus` |
| Pergunta sobre custos dos tiers ou pricing | → Sugerir `/alfred` |
| Precisa de copy para README ou posicionamento | → Sugerir `/draper` |

**Consulta rápida vs. Sessão de planejamento:**
- Pergunta pontual → use a skill aqui no projeto
- Mudança de rumo, redesign, novo PRD → Voltar ao workspace

---

## Referências

Para decisões de arquitetura e patterns, consulte o workspace pai:

- **PRD Original:** `~/Projetos/GitHub/claude-workspace/docs/prd-aws-terraform-library.md`
- **Stack Produção:** `~/Projetos/GitHub/claude-workspace/references/stack-production.md`
- **KTO-Platform (referência):** `~/Projetos/GitHub/kto-platform/`

---

## Memória do Projeto

### Decisões Técnicas

#### [2026-02-04] Versões iniciais
**Contexto:** Definir versões de Terraform e providers para o projeto
**Decisão:** Terraform >= 1.14.0, AWS Provider >= 6.0 < 7.0
**Alternativas:** Versões mais antigas para compatibilidade
**Resultado:** Pendente - projeto iniciando

#### [2026-02-04] Estrutura de módulos em 3 camadas
**Contexto:** Organizar módulos por escopo
**Decisão:** global/ (IAM, Route53), regional/ (VPC, EC2), cross-region/ (replicação)
**Alternativas:** Estrutura plana, estrutura por serviço AWS
**Resultado:** Pendente

#### [2026-02-04] Sistema de tiers via locals
**Contexto:** Permitir presets e customização
**Decisão:** Usar locals.tf para resolver tier defaults com override de variáveis
**Alternativas:** Módulos separados por tier, tfvars por tier
**Resultado:** Pendente

---

## Quando Voltar ao Workspace

Para **consultas rápidas** a especialistas, use as skills globais (`/neo`, `/xavier`, etc.). Para **sessões completas de planejamento**, volte ao workspace:

| Situação | Ação |
|----------|------|
| Mudança de requisitos/escopo | → Workspace: sessão com Morpheus |
| Redesenhar arquitetura de módulos | → Workspace: sessão com Neo |
| Reavaliar viabilidade/custos dos tiers | → Workspace: sessão com Alfred |
| Adicionar serviço AWS não planejado | → Workspace: validar antes |

**Para tudo que é execução** (novos módulos, fixes, testes) → Continuar aqui.

```bash
cd ~/Projetos/GitHub/claude-workspace
claude
```

---

## Status Atual

### Completo (Phases 0-7)

- [x] **Phase 0:** Foundation (_common/naming, _common/tags)
- [x] **Phase 1:** Networking & Compute (VPC, NAT, Security Groups, ALB, Target Group, EC2 ASG)
- [x] **Phase 2:** Data & Security (RDS Aurora, ElastiCache Redis, Secrets Manager, KMS, ACM, WAF, S3)
- [x] **Phase 3:** Observability & Compositions (CloudWatch Logs/Alarms/Dashboard, network-stack, web-tier, data-tier)
- [x] **Phase 4:** Blueprint (standalone-web-app) + Presets
- [x] **Phase 5:** Multi-Account (Organizations, Account Baseline, GuardDuty, CloudTrail, security-baseline, multi-account-foundation)
- [x] **Phase 6:** Multi-Region (Route53 Failover, RDS Global Cluster, ElastiCache Global Datastore, S3 Replication, Secrets Replication)
- [x] **Phase 7:** Enterprise Readiness — 24 new modules, 4 new compositions, blueprint/preset updates
  - IAM & Messaging: iam-role, iam-policy, sns-topic, sqs-queue, eventbridge
  - Backup & DNS: backup-vault, backup-plan, backup-cross-region, backup-cross-account, route53-zones
  - Containers: ecr, ecs-cluster, ecs-service, vpc-endpoints
  - Networking: transit-gateway, nlb
  - Serverless & Data: lambda, api-gateway, dynamodb, rds-instance
  - Storage & Security: efs, security-hub, config-rules, sso-permission-set
  - Compositions: container-tier, serverless-tier, backup-stack, messaging-stack
  - Updates: security-baseline, standalone-web-app, multi-account-foundation, presets

**Total:** 52 módulos, 8 compositions, 2 blueprints, 3 presets

### Próximos passos (manutenção/evolução)
- Exemplos de uso (ver backlog)
- Documentação adicional (getting-started, tier-comparison, architecture)
- Setup CI com terraform-docs (automação de READMEs)
- Testes com Terratest
- Publicação/divulgação

### Bloqueios
- Nenhum

---

## Comandos Úteis

```bash
# Formatar código
terraform fmt -recursive

# Validar sintaxe
terraform validate

# Gerar docs
terraform-docs markdown . > README.md

# Inicializar módulo para teste
cd examples/standalone-starter
terraform init
terraform plan

# Rodar testes
cd tests
go test -v ./...
```

---

## Licença

Copyright 2026 Thiago Canani. Todos os direitos reservados.
Uso proprietário - não distribuir sem autorização.
