# WordPress HA

Deploy de WordPress na AWS usando modulos da AWS Terraform Library. Dois tiers disponiveis para diferentes necessidades.

## Comparacao de Tiers

| Feature | Starter | Standard |
|---------|---------|----------|
| **Custo** | ~$80-100/mes | ~$350-500/mes |
| **Instancias** | 1 (fixa) | 2-4 (auto-scaling) |
| **Database** | RDS MySQL single-AZ | RDS MySQL Multi-AZ |
| **Storage** | Local (per-instance) | EFS (partilhado) |
| **CDN** | - | CloudFront |
| **WAF** | - | WordPress rules + rate limiting |
| **HTTPS** | - | ACM + redirect |
| **Backups** | - | AWS Backup (RDS + EFS) |
| **Monitoring** | - | CloudWatch Alarms + SNS |
| **Uso** | Dev, sites pessoais | Producao, sites de clientes |

## Arquitectura

### Starter

```
Internet → ALB (HTTP) → EC2 → RDS MySQL
```

### Standard

```
Internet → CloudFront → ALB (HTTPS) → ASG (2-4x) → RDS MySQL Multi-AZ
               |            |              |
              WAF         ACM            EFS (uploads)
                                          |
                                      AWS Backup
```

## Quick Start

### Starter

```bash
cd starter
cp terraform.tfvars.example terraform.tfvars
# Editar com valores reais
terraform init && terraform apply
```

### Standard

```bash
cd standard
cp terraform.tfvars.example terraform.tfvars
# Editar com valores reais (inclui ACM certificate ARN)
terraform init && terraform apply
```

## Modulos utilizados

| Modulo | Starter | Standard |
|--------|---------|----------|
| `networking/vpc` | x | x |
| `networking/nat` | x | x |
| `security/security-group` | x3 | x4 |
| `load-balancing/alb` | x | x |
| `load-balancing/target-group` | x | x |
| `data/rds-instance` | x | x |
| `compute/ec2-asg` | x | x |
| `storage/efs` | - | x |
| `cdn/cloudfront-alb` | - | x |
| `security/waf` | - | x |
| `messaging/sns-topic` | - | x |
| `observability/cloudwatch-alarms` | - | x |
| `security/backup-vault` | - | x |
| `security/backup-plan` | - | x |
