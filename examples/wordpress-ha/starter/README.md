# WordPress HA - Starter Tier

Deploy WordPress numa instancia EC2 com ALB e RDS MySQL. Setup simples para desenvolvimento e sites pequenos.

## Custo estimado

~$80-100/mes (us-east-1):
- EC2 t3.small: ~$15/mes
- RDS db.t3.micro: ~$12/mes
- NAT Gateway: ~$32/mes + data
- ALB: ~$16/mes + LCU

## Arquitectura

```
Internet → ALB (HTTP:80) → EC2 (Nginx + PHP + WordPress) → RDS MySQL
```

## Pre-requisitos

- AWS CLI configurado
- Terraform >= 1.14.0

## Deploy

```bash
cp terraform.tfvars.example terraform.tfvars
# Editar terraform.tfvars com valores reais

terraform init
terraform plan
terraform apply
```

## Acesso

Apos o deploy:
- **Site:** `terraform output wordpress_url`
- **Admin:** `terraform output wp_admin_url`

## Limitacoes

- Instancia unica (sem HA)
- Sem HTTPS no ALB
- Sem CDN, WAF, backups ou alarms
- Base de dados single-AZ

Para producao, use o [tier standard](../standard/).

## Limpeza

```bash
terraform destroy
```
