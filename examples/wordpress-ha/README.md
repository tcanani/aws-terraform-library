# WordPress HA

WordPress on AWS, in two sizes. Each folder is a complete configuration.

| | [Starter](starter/) | [Standard](standard/) |
|---|---------|----------|
| **For** | Development, personal sites | Production |
| **Instances** | 1 | 2 to 4, scaled by CPU |
| **Database** | RDS MySQL, single AZ | RDS MySQL, Multi-AZ |
| **Uploads** | Disk of the instance | EFS, shared by the instances |
| **CDN** | - | CloudFront |
| **WAF** | - | WordPress rules and rate limiting |
| **HTTPS** | - | Yes |
| **Backups** | - | AWS Backup, for RDS and EFS |
| **Alarms** | - | CloudWatch and SNS |

## Architecture

```
Starter    Internet → ALB (HTTP) → EC2 → RDS MySQL

Standard   Internet → CloudFront → ALB + WAF → Auto Scaling group → RDS MySQL Multi-AZ
                                                      └→ EFS (uploads)
```

## Usage

```bash
cd starter # or standard
cp terraform.tfvars.example terraform.tfvars
# Set your own values

terraform init
terraform plan
terraform apply
```
