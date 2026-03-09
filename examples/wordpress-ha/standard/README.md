# WordPress HA - Standard Tier

WordPress production-ready com alta disponibilidade, CDN, WAF, backups e monitoring.

## Custo estimado

~$350-500/mes (us-east-1):
- EC2 2x t3.small: ~$30/mes
- RDS db.t3.small Multi-AZ: ~$50/mes
- NAT Gateway: ~$32/mes + data
- ALB: ~$16/mes + LCU
- EFS: ~$0.30/GB-mes
- CloudFront: ~$10-30/mes (depende do trafego)
- WAF: ~$6/mes + requests
- Backup: ~$0.05/GB-mes

## Arquitectura

```
Internet → CloudFront (CDN + cache) → ALB (HTTPS:443) → ASG (2-4 instancias)
                                        ↓                    ↓           ↓
                                       WAF               RDS MySQL    EFS
                                    (WordPress            Multi-AZ   (uploads
                                      rules)                         partilhados)
```

## Pre-requisitos

- AWS CLI configurado
- Terraform >= 1.14.0
- Certificado ACM para o dominio (ALB)
- Certificado ACM em us-east-1 para CloudFront (se usar dominio custom)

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
- **CloudFront:** `terraform output cloudfront_domain_name`

## Features

| Feature | Detalhes |
|---------|----------|
| **HA** | ASG min=2, max=4 com auto-scaling por CPU (70%) |
| **Database** | RDS MySQL Multi-AZ com backup 7 dias |
| **Storage** | EFS para uploads partilhados entre instancias |
| **CDN** | CloudFront para cache de assets estaticos |
| **Security** | WAF com regras WordPress, rate limiting, SQLi/XSS |
| **Backup** | AWS Backup para RDS e EFS |
| **Monitoring** | CloudWatch Alarms + SNS email |
| **HTTPS** | ACM certificate no ALB + redirect HTTP→HTTPS |

## DNS

Apos o deploy, criar um CNAME record apontando o dominio para o CloudFront:
```
www.example.com → dxxxxx.cloudfront.net
```

## Limpeza

```bash
terraform destroy
```

Nota: RDS com `skip_final_snapshot = false` vai criar um snapshot final antes de destruir.
