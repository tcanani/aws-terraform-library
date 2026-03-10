# Module Distribution Strategy: HCP Terraform Private Registry

> Plano para migrar de GitHub source (repo inteiro) para HCP Terraform private registry (download individual + versionamento).

## Status: Completo (2026-02-22)

Todos os 83 componentes publicados no HCP Terraform private registry (69 modulos + 12 composicoes + 2 blueprints) com prefixos de categoria (`module-`, `composition-`, `blueprint-`). Auto-versioning via GitHub Actions com verificacao automatica (Phase 4).

---

## Problema

Clientes consomem modulos via `github.com/canani/aws-terraform-library//modules/...`, o que:
- Baixa o repo inteiro (~75 modulos) para cada modulo referenciado
- Nao suporta version constraints (`~> 1.0`)
- Nao tem catalogo navegavel ou docs automaticos

## Solucao

HCP Terraform free tier com private registry:
- **Org:** `canani`
- **73 items:** 61 modulos + 10 compositions + 2 blueprints
- **Versao inicial:** v1.0.0
- **Monorepo nativo:** tag prefixes + source directories

## Fluxo

```
Dev push → GitHub → webhook → HCP Terraform Registry
                                    ↓
Cliente (terraform init) → baixa SO o modulo pedido
```

## Steps

### Step 1: Criar org no HCP Terraform (manual)
1. Registrar em `app.terraform.io` (free tier)
2. Criar organizacao `canani`
3. Conectar VCS provider (GitHub)

### Step 2: Manifesto de modulos
Criar `registry/modules.json` com 73 entries mapeando name, path e tag prefix.

### Step 3: Script de registro via API
Criar `registry/register-modules.sh` que registra os 73 modulos via API do HCP Terraform.

### Step 4: Atualizar compositions/blueprints
Trocar relative paths por registry sources em 12 arquivos:
```hcl
# Antes:
source = "../../modules/regional/load-balancing/alb"

# Depois:
source  = "app.terraform.io/canani/module-alb/aws"
version = "~> 1.0"
```

### Step 5: Tags iniciais v1.0.0
Script para criar 72 tags (ex: `module-vpc-v1.0.0`, `module-ec2-asg-v1.0.0`).
Ordem: modulos atomicos primeiro, depois compositions/blueprints.

### Step 6: GitHub Actions auto-versioning
Workflow que detecta modulos alterados em push to main, incrementa versao e cria tag.

### Step 7: Atualizar exemplos
25+ arquivos em `examples/` para usar registry source.

### Step 8: Documentacao
Atualizar `docs/getting-started.md` com auth e consumo via registry.

---

## Mapeamento Completo

### Convencao de nomes (atualizado 2026-02-22)

Todos os modulos no registry usam prefixos de categoria para facilitar filtragem:

| Categoria | Prefixo | Exemplo |
|-----------|---------|---------|
| Modulos (60) | `module-` | `module-vpc`, `module-alb` |
| Compositions (10) | `composition-` | `composition-network-stack` |
| Blueprints (2) | `blueprint-` | `blueprint-standalone-web-app` |

O mapeamento completo esta em `scripts/module-map.json` (single source of truth, 72 entradas).

### Compositions (10)

| Registry Name | Source Directory | Tag Prefix |
|---|---|---|
| composition-network-stack | compositions/network-stack | composition-network-stack- |
| composition-web-tier | compositions/web-tier | composition-web-tier- |
| composition-data-tier | compositions/data-tier | composition-data-tier- |
| composition-security-baseline | compositions/security-baseline | composition-security-baseline- |
| composition-container-tier | compositions/container-tier | composition-container-tier- |
| composition-serverless-tier | compositions/serverless-tier | composition-serverless-tier- |
| composition-backup-stack | compositions/backup-stack | composition-backup-stack- |
| composition-messaging-stack | compositions/messaging-stack | composition-messaging-stack- |
| composition-kubernetes-tier | compositions/kubernetes-tier | composition-kubernetes-tier- |
| composition-ci-cd-stack | compositions/ci-cd-stack | composition-ci-cd-stack- |

### Blueprints (2)

| Registry Name | Source Directory | Tag Prefix |
|---|---|---|
| blueprint-standalone-web-app | blueprints/standalone-web-app | blueprint-standalone-web-app- |
| blueprint-multi-account-foundation | blueprints/multi-account-foundation | blueprint-multi-account-foundation- |

---

## Consumo pelo Cliente

```hcl
# Modulo atomico
module "vpc" {
  source  = "app.terraform.io/canani/module-vpc/aws"
  version = "~> 1.0"
  name        = "my-project"
  environment = "production"
  tier        = "standard"
}

# Composition
module "web_tier" {
  source  = "app.terraform.io/canani/composition-web-tier/aws"
  version = "~> 1.0"
  name        = "my-project"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id
}
```

**Auth:** `terraform login` (uma vez) ou `TF_TOKEN_app_terraform_io` env var.
**State backend:** Continua em S3 (registry so distribui codigo dos modulos).
