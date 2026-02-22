# Module Distribution Strategy: HCP Terraform Private Registry

> Plano para migrar de GitHub source (repo inteiro) para HCP Terraform private registry (download individual + versionamento).

## Status: Pendente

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
Script para criar 73 tags (ex: `vpc-v1.0.0`, `ec2-asg-v1.0.0`).
Ordem: modulos atomicos primeiro, depois compositions/blueprints.

### Step 6: GitHub Actions auto-versioning
Workflow que detecta modulos alterados em push to main, incrementa versao e cria tag.

### Step 7: Atualizar exemplos
25+ arquivos em `examples/` para usar registry source.

### Step 8: Documentacao
Atualizar `docs/getting-started.md` com auth e consumo via registry.

---

## Mapeamento Completo

### Modulos Atomicos (61)

| Registry Name | Source Directory | Tag Prefix |
|---|---|---|
| vpc | modules/regional/networking/vpc | vpc- |
| nat | modules/regional/networking/nat | nat- |
| transit-gateway | modules/regional/networking/transit-gateway | transit-gateway- |
| vpc-endpoints | modules/regional/networking/vpc-endpoints | vpc-endpoints- |
| ec2-asg | modules/regional/compute/ec2-asg | ec2-asg- |
| ec2-instance | modules/regional/compute/ec2-instance | ec2-instance- |
| ecr | modules/regional/compute/ecr | ecr- |
| ecs-cluster | modules/regional/compute/ecs-cluster | ecs-cluster- |
| ecs-service | modules/regional/compute/ecs-service | ecs-service- |
| eks-cluster | modules/regional/compute/eks-cluster | eks-cluster- |
| eks-node-group | modules/regional/compute/eks-node-group | eks-node-group- |
| eks-fargate-profile | modules/regional/compute/eks-fargate-profile | eks-fargate-profile- |
| eks-addons | modules/regional/compute/eks-addons | eks-addons- |
| lambda | modules/regional/compute/lambda | lambda- |
| api-gateway | modules/regional/compute/api-gateway | api-gateway- |
| alb | modules/regional/load-balancing/alb | alb- |
| nlb | modules/regional/load-balancing/nlb | nlb- |
| target-group | modules/regional/load-balancing/target-group | target-group- |
| rds-aurora | modules/regional/data/rds-aurora | rds-aurora- |
| rds-instance | modules/regional/data/rds-instance | rds-instance- |
| elasticache-redis | modules/regional/data/elasticache-redis | elasticache-redis- |
| dynamodb | modules/regional/data/dynamodb | dynamodb- |
| sns-topic | modules/regional/messaging/sns-topic | sns-topic- |
| sqs-queue | modules/regional/messaging/sqs-queue | sqs-queue- |
| eventbridge | modules/regional/messaging/eventbridge | eventbridge- |
| cloudwatch-logs | modules/regional/observability/cloudwatch-logs | cloudwatch-logs- |
| cloudwatch-alarms | modules/regional/observability/cloudwatch-alarms | cloudwatch-alarms- |
| cloudwatch-dashboard | modules/regional/observability/cloudwatch-dashboard | cloudwatch-dashboard- |
| secrets-manager | modules/regional/secrets/secrets-manager | secrets-manager- |
| kms | modules/regional/security/kms | kms- |
| security-group | modules/regional/security/security-group | security-group- |
| acm | modules/regional/security/acm | acm- |
| waf | modules/regional/security/waf | waf- |
| guardduty | modules/regional/security/guardduty | guardduty- |
| cloudtrail | modules/regional/security/cloudtrail | cloudtrail- |
| backup-vault | modules/regional/security/backup-vault | backup-vault- |
| backup-plan | modules/regional/security/backup-plan | backup-plan- |
| security-hub | modules/regional/security/security-hub | security-hub- |
| config-rules | modules/regional/security/config-rules | config-rules- |
| s3-bucket | modules/regional/storage/s3-bucket | s3-bucket- |
| efs | modules/regional/storage/efs | efs- |
| codebuild | modules/regional/cicd/codebuild | codebuild- |
| codepipeline | modules/regional/cicd/codepipeline | codepipeline- |
| codedeploy | modules/regional/cicd/codedeploy | codedeploy- |
| organization | modules/global/account/organization | organization- |
| account-baseline | modules/global/account/account-baseline | account-baseline- |
| cloudfront-alb | modules/global/cdn/cloudfront-alb | cloudfront-alb- |
| route53-failover | modules/global/dns/route53-failover | route53-failover- |
| route53-zones | modules/global/dns/route53-zones | route53-zones- |
| iam-role | modules/global/iam/iam-role | iam-role- |
| iam-policy | modules/global/iam/iam-policy | iam-policy- |
| sso-permission-set | modules/global/iam/sso-permission-set | sso-permission-set- |
| irsa | modules/global/iam/irsa | irsa- |
| terraform-backend | modules/global/state/terraform-backend | terraform-backend- |
| rds-global-cluster | modules/cross-region/rds-global-cluster | rds-global-cluster- |
| elasticache-global-datastore | modules/cross-region/elasticache-global-datastore | elasticache-global-datastore- |
| s3-replication | modules/cross-region/s3-replication | s3-replication- |
| secrets-replication | modules/cross-region/secrets-replication | secrets-replication- |
| backup-cross-region | modules/cross-region/backup-cross-region | backup-cross-region- |
| backup-cross-account | modules/cross-region/backup-cross-account | backup-cross-account- |

### Compositions (10)

| Registry Name | Source Directory | Tag Prefix |
|---|---|---|
| network-stack | compositions/network-stack | network-stack- |
| web-tier | compositions/web-tier | web-tier- |
| data-tier | compositions/data-tier | data-tier- |
| security-baseline | compositions/security-baseline | security-baseline- |
| container-tier | compositions/container-tier | container-tier- |
| serverless-tier | compositions/serverless-tier | serverless-tier- |
| backup-stack | compositions/backup-stack | backup-stack- |
| messaging-stack | compositions/messaging-stack | messaging-stack- |
| kubernetes-tier | compositions/kubernetes-tier | kubernetes-tier- |
| ci-cd-stack | compositions/ci-cd-stack | ci-cd-stack- |

### Blueprints (2)

| Registry Name | Source Directory | Tag Prefix |
|---|---|---|
| standalone-web-app | blueprints/standalone-web-app | standalone-web-app- |
| multi-account-foundation | blueprints/multi-account-foundation | multi-account-foundation- |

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
