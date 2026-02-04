# AWS Terraform Library

> Biblioteca modular de Infrastructure as Code para AWS com sistema de tiers e suporte a standalone/multi-account.

## Contexto

**Origem:** Validado via claude-workspace em 2026-02-04
**PRD:** `docs/prd.md`
**Status:** Em desenvolvimento (Phase 0)

### Problema que resolve

Criar infraestrutura AWS do zero e repetitivo, propenso a erros de seguranca, e dificil de escalar. Esta biblioteca oferece modulos pre-configurados com diferentes niveis de robustez (tiers) para atender desde MVPs ate enterprise.

### Publico-alvo

- DevOps Engineers que precisam provisionar infra AWS
- Consultores que atendem multiplos clientes
- Times que querem infraestrutura production-ready sem reinventar a roda

---

## Arquitetura

### Stack

| Componente | Tecnologia | Versao |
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
+-- modules/                    # Modulos atomicos
|   +-- global/                 # Recursos globais (IAM, Route53, CloudFront)
|   +-- regional/               # Recursos regionais (VPC, EC2, RDS)
|   +-- cross-region/           # Replicacao cross-region
|
+-- compositions/               # Combinacoes de modulos
|   +-- network-stack/
|   +-- web-tier/
|   +-- data-tier/
|
+-- blueprints/                 # Arquiteturas completas
|   +-- standalone-web-app/
|   +-- multi-account-foundation/
|
+-- presets/                    # Configuracoes de tier
|   +-- starter.yaml
|   +-- standard.yaml
|   +-- enterprise.yaml
|
+-- examples/                   # Exemplos de uso
+-- docs/                       # Documentacao
+-- tests/                      # Testes (terratest)
```

### Sistema de Tiers

| Tier | Custo | HA | WAF | Multi-Region |
|------|-------|-----|-----|--------------|
| Starter | ~$200/mes | Single-AZ | Nao | Nao |
| Standard | ~$650/mes | Multi-AZ | Basico | Nao |
| Enterprise | ~$2000/mes | Multi-AZ | Completo | Sim |

Usuarios podem escolher um tier ou customizar features individualmente.

### Account Modes

- **Standalone:** Tudo em uma conta AWS (startups, projetos menores)
- **Multi-Account:** AWS Organizations com contas separadas (empresas)

---

## Convencoes

### Codigo Terraform

- **Versao:** Terraform >= 1.14.0
- **Formato:** `terraform fmt` obrigatorio
- **Validacao:** `terraform validate` deve passar
- **Naming:** snake_case para resources e variables
- **Commits:** Mensagens em ingles, descritivas
- **Branches:** `feature/nome`, `fix/nome`

### Estrutura de Modulo

```
modules/regional/networking/vpc/
+-- main.tf           # Recursos principais
+-- variables.tf      # Inputs (com defaults para tiers)
+-- outputs.tf        # Outputs padronizados
+-- versions.tf       # Constraints de versao
+-- locals.tf         # Logica de tier/customizacao
+-- README.md         # Gerado por terraform-docs
```

### Variaveis Obrigatorias em Todo Modulo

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

### Outputs Obrigatorios em Todo Modulo

```hcl
output "id" { }
output "arn" { }
output "name" { }
```

---

## Comportamentos Automaticos

Durante o desenvolvimento, o Claude deve:

### Ao criar modulos:
- Seguir estrutura padrao (main.tf, variables.tf, outputs.tf, versions.tf)
- Incluir suporte a tiers via locals
- Documentar todas as variaveis
- Criar exemplo de uso

### Ao modificar modulos existentes:
- Manter backward compatibility quando possivel
- Se breaking change, documentar em CHANGELOG
- Atualizar README via terraform-docs

### Ao identificar padrao reutilizavel:
- Extrair para modulo separado
- Considerar se e global, regional, ou cross-region

### Ao tomar decisoes tecnicas:
- Registrar em "Decisoes Tecnicas" abaixo
- Considerar impacto nos tres tiers

---

## Referencias

Para decisoes de arquitetura e patterns, consulte o workspace pai:

- **PRD Original:** `~/Projetos/GitHub/claude-workspace/docs/prd-aws-terraform-library.md`
- **Stack Producao:** `~/Projetos/GitHub/claude-workspace/references/stack-production.md`
- **KTO-Platform (referencia):** `~/Projetos/GitHub/kto-platform/`

---

## Memoria do Projeto

### Decisoes Tecnicas

#### [2026-02-04] Versoes iniciais
**Contexto:** Definir versoes de Terraform e providers para o projeto
**Decisao:** Terraform >= 1.14.0, AWS Provider >= 6.0 < 7.0
**Alternativas:** Versoes mais antigas para compatibilidade
**Resultado:** Pendente - projeto iniciando

#### [2026-02-04] Estrutura de modulos em 3 camadas
**Contexto:** Organizar modulos por escopo
**Decisao:** global/ (IAM, Route53), regional/ (VPC, EC2), cross-region/ (replicacao)
**Alternativas:** Estrutura plana, estrutura por servico AWS
**Resultado:** Pendente

#### [2026-02-04] Sistema de tiers via locals
**Contexto:** Permitir presets e customizacao
**Decisao:** Usar locals.tf para resolver tier defaults com override de variaveis
**Alternativas:** Modulos separados por tier, tfvars por tier
**Resultado:** Pendente

---

## Quando Voltar ao Workspace

| Situacao | Acao |
|----------|------|
| Mudanca de requisitos/escopo | Workspace: revalidar PRD |
| Duvida sobre arquitetura | Workspace: consultar Neo |
| Adicionar servico AWS nao planejado | Workspace: validar antes |

**Caminho de volta:**
```bash
cd ~/Projetos/GitHub/claude-workspace
```

---

## Status Atual

### Em progresso
- [ ] Phase 0: Foundation

### Proximos passos
1. Criar modulo _common (tags, naming)
2. Criar versions.tf padrao
3. Criar primeiro modulo (vpc)
4. Setup CI com terraform-docs

### Bloqueios
- Nenhum

---

## Comandos Uteis

```bash
# Formatar codigo
terraform fmt -recursive

# Validar sintaxe
terraform validate

# Gerar docs
terraform-docs markdown . > README.md

# Inicializar modulo para teste
cd examples/standalone-starter
terraform init
terraform plan

# Rodar testes
cd tests
go test -v ./...
```

---

## Licenca

Copyright 2026 Thiago Canani / 56Bit Ltd. Todos os direitos reservados.
Uso proprietario - nao distribuir sem autorizacao.
