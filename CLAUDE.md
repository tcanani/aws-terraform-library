# AWS Terraform Library

> Biblioteca modular de Infrastructure as Code para AWS com sistema de tiers e suporte a standalone/multi-account.

## Contexto

**Origem:** Validado via claude-workspace em 2026-02-04
**PRD:** `docs/prd.md`
**Status:** Em desenvolvimento (Phase 0)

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

## Especialistas (via claude-workspace)

Este projeto tem acesso aos especialistas do workspace pai via `/consult`. Eles podem ser consultados **sem sair do projeto** para dúvidas pontuais durante o desenvolvimento.

**Uso:** `/consult [especialista] [tema]` ou "consulte [especialista] sobre [tema]"

| Nome | Quando usar neste projeto |
|------|--------------------------|
| **Neo** | Decisões de arquitetura Terraform, patterns de módulos, trade-offs |
| **Xavier** | Aprender conceitos Terraform/HCL, entender patterns AWS |
| **Morpheus** | Revalidar escopo, questionar premissas do sistema de tiers |
| **Alfred** | Custos reais dos tiers, pricing para clientes |
| **Draper** | Posicionamento da biblioteca, documentação de marketing |

**Exemplos:**
```
/consult neo melhor pattern para módulos com multi-region
/consult xavier como funciona state locking com DynamoDB
/consult alfred custo real do tier Enterprise numa conta AWS
```

**Consulta rápida vs. Sessão de planejamento:**
- Pergunta pontual → `/consult` aqui no projeto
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

Para **consultas rápidas** a especialistas, use `/consult` (funciona daqui). Para **sessões completas de planejamento**, volte ao workspace:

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

### Em progresso
- [ ] Phase 0: Foundation

### Próximos passos
1. Criar módulo _common (tags, naming)
2. Criar versions.tf padrão
3. Criar primeiro módulo (vpc)
4. Setup CI com terraform-docs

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
