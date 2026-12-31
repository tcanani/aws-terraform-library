# WordPress HA - Standard

WordPress for production: several instances, a Multi-AZ database, CDN, WAF, backups and alarms.

```
Internet → CloudFront → ALB + WAF → Auto Scaling group (2 to 4) → RDS MySQL Multi-AZ
                                             └→ EFS (uploads)
```

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- With your own domain, two ACM certificates for it: one in us-east-1 for CloudFront, and one in the region of the deployment for the load balancer

Without a domain, leave `domain_name` and both certificates out. The site uses the CloudFront address, and CloudFront reaches the load balancer over HTTP.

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
- CloudFront address: `terraform output cloudfront_domain_name`

With your own domain, create a CNAME record that points to the CloudFront address.

## What's Included

| Area | Details |
|------|---------|
| **Availability** | 2 to 4 instances, scaled at 70% CPU, and NAT gateways in 2 zones |
| **Database** | RDS MySQL Multi-AZ, automated backups kept for 7 days |
| **Storage** | EFS for the uploads, shared by the instances |
| **CDN** | CloudFront, caching static files |
| **Security** | WAF with WordPress, SQL injection and rate limiting rules |
| **Backup** | AWS Backup for RDS and EFS |
| **Alarms** | CloudWatch alarms, sent by e-mail through SNS |

## Limitations

- Plugins and themes installed in wp-admin exist only on the instance that served the request. Add them to `user_data` so that every instance has them.
- The administrator password is part of the launch template and of the Terraform state. Change it after the first sign-in.

## Estimated Cost

About $350 to $500 a month in us-east-1. It varies with traffic.

## Clean Up

```bash
terraform destroy
```

RDS takes a final snapshot before it is deleted, and the snapshot stays in the account.
