# Workflow de Desenvolvimento e Distribuicao

Como a AWS Terraform Library e desenvolvida, publicada e consumida.

---

## Visao Geral

```
Desenvolvimento local         GitHub              HCP Terraform Registry
  (relative paths)    -->   (push to main)   -->   (converte + publica)
       |                                                   |
       v                                                   v
  terraform init                                    Projetos clientes
  (usa modulos locais)                              (terraform init)
```

**Estrategia dual-source**: o branch `main` usa relative paths (testavel localmente). As tags de publicacao contem registry sources (funciona para clientes).

---

## 1. Desenvolvimento (local)

Trabalhamos normalmente no repositorio local. Compositions e blueprints usam relative paths:

```hcl
# compositions/network-stack/main.tf
module "vpc" {
  source = "../../modules/regional/networking/vpc"
  # ...
}
```

Isso permite testar mudancas em modulos e compositions juntos, sem precisar publicar:

```bash
# Editar um modulo
vim modules/regional/networking/vpc/main.tf

# Testar a composition que usa esse modulo
cd compositions/network-stack
terraform init && terraform plan
# → usa o modulo local modificado, nao o do registry
```

### Script de conversao

O script `scripts/swap-sources.py` converte entre os dois formatos:

```bash
# Para desenvolvimento (relative paths)
python3 scripts/swap-sources.py local

# Para publicacao (registry sources)
python3 scripts/swap-sources.py registry
```

O mapeamento esta em `scripts/module-map.json` (single source of truth para 72 entradas).

---

## 2. Publicacao (automatica via GitHub Actions)

Ao fazer `git push origin main`, o workflow `.github/workflows/publish-modules.yml` executa automaticamente:

### Fase 0 — Auto-registro (se necessario)

Verifica se cada modulo alterado ja existe no HCP Terraform registry. Se nao existir, registra automaticamente via API. Isso elimina a necessidade de registro manual ao adicionar novos modulos.

Requer os secrets `HCP_TF_TOKEN` e `TF_OAUTH_TOKEN_ID` configurados no GitHub.

### Fase 1 — Modulos (tag direta)

1. Detecta quais modulos mudaram comparando com o commit anterior
2. Determina o bump de versao baseado na mensagem de commit:
   - `BREAKING CHANGE:` no corpo → **major** (v1.0.0 → v2.0.0)
   - `feat:` no titulo → **minor** (v1.0.0 → v1.1.0)
   - qualquer outro → **patch** (v1.0.0 → v1.0.1)
3. Cria tags apontando para HEAD (commit do main)

### Fase 2 — Compositions/Blueprints (tag com conversao)

1. Roda `swap-sources.py registry` (converte relative → registry)
2. Cria commit no branch `registry-releases` (o commit precisa estar num branch para HCP Terraform acessar)
3. Push do branch `registry-releases` (force-push)
4. Cria tags apontando para esse commit convertido

### Fase 3 — Push de tags

Tags sao pushadas **individualmente** com 3s de delay entre cada uma.
HCP Terraform precisa de um webhook separado por tag para processar cada modulo.

### Fase 4 — Verificacao automatica

Aguarda 60s para o HCP Terraform processar os webhooks, depois consulta a API para cada modulo publicado. Se o status nao for `ok` apos 2 tentativas (com 30s de intervalo), o workflow falha — garantindo visibilidade de problemas de publicacao.

Requer o secret `HCP_TF_TOKEN` configurado no GitHub (token de API do HCP Terraform).

**Resultado**: main fica com relative paths, tags de compositions/blueprints contem registry sources, e a publicacao e verificada automaticamente.

### Exemplo

```bash
# Alterar modulo VPC + composition network-stack
vim modules/regional/networking/vpc/main.tf
vim compositions/network-stack/main.tf

git commit -m "feat: Add IPAM support to VPC module"
git push origin main

# GitHub Actions:
#   Fase 1: module-vpc-v1.1.0 (tag no HEAD)
#   Fase 2: composition-network-stack-v1.2.0 (tag no commit convertido)
# HCP Terraform publica ambos automaticamente
```

### Versionamento por modulo

Cada modulo tem versionamento independente. Alterar apenas o VPC cria tag apenas para VPC. Os outros 71 modulos permanecem na versao atual.

---

## 3. Consumo (projetos de clientes)

Clientes (ou nossos proprios projetos) consomem do HCP Terraform private registry:

```hcl
# Autenticar uma vez
# terraform login

module "vpc" {
  source  = "app.terraform.io/canani/module-vpc/aws"
  version = "~> 1.0"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Vantagens do registry vs GitHub direto

| Aspecto | GitHub source | HCP Terraform Registry |
|---------|---------------|------------------------|
| Download | Repo inteiro (~5MB+) | Apenas o modulo (~20KB) |
| Versionamento | Branch/tag manual | Semver automatico (`~> 1.0`) |
| Lock file | Sem version lock | `.terraform.lock.hcl` com versao exata |
| Upgrade | Mudar ref manual | `terraform init -upgrade` |
| Discovery | Precisa saber o path | UI do registry lista tudo |

---

## 4. Por que precisamos do GitHub?

**Sim, o GitHub continua essencial.** Ele tem 3 papeis:

### 4.1 Repositorio de codigo fonte

O codigo-fonte dos modulos vive no GitHub. O HCP Terraform nao armazena codigo — ele so le do GitHub via webhook VCS quando uma tag e criada.

### 4.2 CI/CD (GitHub Actions)

O workflow de auto-versioning e conversao de sources roda no GitHub Actions. Ele detecta mudancas, converte relative paths para registry sources, calcula a proxima versao e cria tags automaticamente.

### 4.3 VCS Provider para o Registry

O HCP Terraform usa OAuth para conectar ao GitHub. Quando uma tag e criada, o webhook notifica o HCP Terraform, que baixa o codigo do GitHub e publica a versao no registry.

### Fluxo completo

```
Editor local (relative paths)
    |
    v
git push origin main
    |
    v
GitHub Actions
    |
    ├── Fase 1: Modulos
    │   ├── Detecta: modules/regional/networking/vpc/ mudou
    │   ├── Ultima tag: module-vpc-v1.1.0, bump: minor
    │   └── Cria tag: module-vpc-v1.2.0 → aponta para HEAD
    │
    ├── Fase 2: Compositions/Blueprints
    │   ├── Detecta: compositions/network-stack/ mudou
    │   ├── Roda swap-sources.py registry (converte sources)
    │   ├── Commit no branch registry-releases (push --force)
    │   └── Cria tag: composition-network-stack-v1.2.0 → aponta para commit convertido
    │
    ├── Fase 3: Push individual de cada tag (3s delay)
    │        |
    │        v
    │   GitHub Webhook → HCP Terraform
    │        |
    │        ├── module-vpc-v1.2.0: baixa modules/regional/networking/vpc/
    │        ├── composition-network-stack-v1.2.0: baixa compositions/network-stack/
    │        │   (com source = "app.terraform.io/canani/module-vpc/aws")
    │        └── Publica ambos no registry
    │
    └── Fase 4: Verificacao (API check)
         ├── Aguarda 60s para processamento
         ├── Consulta API do HCP Terraform para cada modulo
         ├── Retry automatico (max 2x com 30s delay) para status "pending"
         └── Falha o workflow se algum modulo nao publicar
              |
              v
         Clientes: terraform init -upgrade
              → Baixa versoes novas do registry
```

---

## 5. Configuracao atual

| Componente | Valor |
|------------|-------|
| GitHub repo | `tcanani/aws-terraform-library` (privado) |
| HCP Terraform org | `canani` |
| Registry URL | `app.terraform.io/canani/<modulo>/aws` |
| Modulos publicados | 77 (64 modulos + 11 compositions + 2 blueprints), com prefixos `module-`/`composition-`/`blueprint-` |
| Versao inicial | v1.0.0 (todos) |
| Module map | `scripts/module-map.json` (single source of truth) |
| Conversao de sources | `scripts/swap-sources.py` (local ↔ registry) |
| VCS OAuth Token | Configurado via HCP Terraform UI |
| Auto-versioning | `.github/workflows/publish-modules.yml` |

---

## 6. Operacoes comuns

### Publicar um fix

```bash
git commit -m "fix: Correct security group egress rule"
git push origin main
# → patch bump automatico (v1.0.0 → v1.0.1)
```

### Publicar uma feature

```bash
git commit -m "feat: Add IPAM support to VPC module"
git push origin main
# → minor bump automatico (v1.0.0 → v1.1.0)
```

### Breaking change

```bash
git commit -m "refactor: Change VPC output structure

BREAKING CHANGE: output 'subnet_ids' renamed to 'private_subnet_ids'"
git push origin main
# → major bump automatico (v1.0.0 → v2.0.0)
```

### Testar localmente uma composition com modulo alterado

```bash
# Editar modulo
vim modules/regional/networking/vpc/main.tf

# Testar composition que usa o modulo
cd compositions/network-stack
terraform init    # usa ../../modules/regional/networking/vpc (local)
terraform plan    # reflete a alteracao local
```

### Verificar versoes publicadas

```bash
# No HCP Terraform UI:
# https://app.terraform.io/app/canani/registry/modules

# Via API:
curl -s -H "Authorization: Bearer $TF_TOKEN" \
  "https://app.terraform.io/api/v2/organizations/canani/registry-modules/private/canani/module-vpc/aws" \
  | jq '.data.attributes."version-statuses"'
```

### Atualizar modulos em projeto cliente

```bash
cd projeto-cliente/
terraform init -upgrade
# Baixa novas versoes dentro do constraint (~> 1.0)
```

### Adicionar novo modulo ao mapeamento

Editar `scripts/module-map.json` e adicionar a entrada:

```json
"module-new-module": { "path": "modules/regional/compute/new-module", "tag_prefix": "module-new-module-" }
```

Nao precisa editar o GitHub Actions workflow — ele le do JSON automaticamente.

---

## 7. Consideracoes

### Antes de tornar o repo publico

1. Desabilitar push de sessoes do Entire CLI: `entire disable` → `entire enable --skip-push-sessions`
2. Deletar branch de transcripts: `git push origin --delete entire/checkpoints/v1`
3. Considerar mudar para public registry (nao precisa de `terraform login`)

### Limites do HCP Terraform free tier

- 500 managed resources (para quem roda `terraform apply` no HCP)
- Private registry: **sem limite** de modulos ou versoes
- Nos usamos apenas o private registry, nao rodamos apply no HCP
