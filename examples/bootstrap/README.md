# Bootstrap

Creates the Terraform remote state backend (S3 bucket + DynamoDB table for state locking). Run this once before deploying any other infrastructure.

## What's Included

- S3 bucket for Terraform state storage (encrypted, versioned)
- DynamoDB table for state locking
- Backend configuration output ready to copy into your projects

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)

## Usage

```bash
terraform init
terraform plan
terraform apply

# Copy the backend_config output into your other projects:
terraform output backend_config
```

After applying, add the output values to your project's backend configuration:

```hcl
terraform {
  backend "s3" {
    bucket         = "<from output>"
    key            = "myproject/terraform.tfstate"
    use_lockfile   = true # replaces the deprecated dynamodb_table
    region         = "us-east-1"
    encrypt        = true
  }
}
```

## Tier

Starter

## Estimated Cost

~$1-2/month (S3 storage + DynamoDB on-demand)
