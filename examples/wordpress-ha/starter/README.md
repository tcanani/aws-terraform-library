# WordPress HA - Starter

WordPress on one EC2 instance, behind a load balancer, with RDS MySQL. For development and small sites.

```
Internet → ALB (HTTP) → EC2 (Nginx, PHP, WordPress) → RDS MySQL
```

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# Set your own values

terraform init
terraform plan
terraform apply
```

After the apply:

- Site: `terraform output wordpress_url`
- Admin: `terraform output wp_admin_url`

## Limitations

- One instance and a single-AZ database: no high availability
- No HTTPS, CDN, WAF, backups or alarms
- The administrator password is part of the launch template and of the Terraform state. Change it after the first sign-in

For production, use the [standard](../standard/) version.

## Estimated Cost

About $80 to $100 a month in us-east-1. The largest items are the NAT gateway, the load balancer, the instance and the database.

## Clean Up

```bash
terraform destroy
```
