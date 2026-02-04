# ACM Certificate Module

Terraform module for creating AWS Certificate Manager (ACM) certificates with automatic DNS validation via Route 53.

## Features

- **Automatic DNS Validation**: Creates Route 53 records for certificate validation
- **Wildcard Support**: Optionally include wildcard subdomain (*.domain.com)
- **Multiple SANs**: Support for multiple Subject Alternative Names
- **Validation Wait**: Optionally wait for certificate validation to complete
- **Certificate Transparency**: Configurable CT logging

## Usage

### Basic (with Route 53 DNS Validation)

```hcl
module "certificate" {
  source = "path/to/modules/regional/security/acm"

  name        = "myapp"
  environment = "production"

  domain_name = "example.com"
  zone_id     = data.aws_route53_zone.main.zone_id

  # Includes *.example.com by default
}

# Use the certificate ARN
resource "aws_lb_listener" "https" {
  # ...
  certificate_arn = module.certificate.validated_arn
}
```

### With Additional SANs

```hcl
module "certificate" {
  source = "path/to/modules/regional/security/acm"

  name        = "myapp"
  environment = "production"

  domain_name = "example.com"
  zone_id     = data.aws_route53_zone.main.zone_id

  subject_alternative_names = [
    "api.example.com",
    "admin.example.com",
    "app.example.com",
  ]
}
```

### Without Wildcard

```hcl
module "certificate" {
  source = "path/to/modules/regional/security/acm"

  name        = "myapp"
  environment = "production"

  domain_name = "api.example.com"
  zone_id     = data.aws_route53_zone.main.zone_id

  wildcard = false
}
```

### CloudFront Certificate (us-east-1)

CloudFront requires certificates in us-east-1. Use a provider alias:

```hcl
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "cloudfront_certificate" {
  source = "path/to/modules/regional/security/acm"

  providers = {
    aws = aws.us_east_1
  }

  name        = "myapp"
  environment = "production"

  domain_name = "cdn.example.com"
  zone_id     = data.aws_route53_zone.main.zone_id
}
```

### Manual Validation (No Route 53)

```hcl
module "certificate" {
  source = "path/to/modules/regional/security/acm"

  name        = "myapp"
  environment = "production"

  domain_name               = "example.com"
  create_validation_records = false
  wait_for_validation       = false
}

# Get validation records to create manually
output "validation_options" {
  value = module.certificate.domain_validation_options
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix for all resources | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| domain_name | Primary domain name for the certificate | `string` | n/a | yes |
| tier | Preset tier (starter/standard/enterprise) | `string` | `null` | no |
| subject_alternative_names | Additional domain names (SANs) | `list(string)` | `[]` | no |
| wildcard | Include wildcard subdomain | `bool` | `true` | no |
| validation_method | Validation method (DNS or EMAIL) | `string` | `"DNS"` | no |
| zone_id | Route 53 hosted zone ID for DNS validation | `string` | `null` | no |
| create_validation_records | Create Route 53 validation records | `bool` | `true` | no |
| wait_for_validation | Wait for certificate validation | `bool` | `true` | no |
| validation_timeout | Timeout for certificate validation | `string` | `"45m"` | no |
| transparency_logging_enabled | Enable Certificate Transparency logging | `bool` | `true` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Certificate ID |
| arn | Certificate ARN |
| name | Certificate domain name |
| certificate_arn | Certificate ARN (alias) |
| domain_name | Primary domain name |
| subject_alternative_names | Subject alternative names |
| status | Certificate status |
| domain_validation_options | Domain validation options |
| validation_record_fqdns | FQDNs of validation records |
| validated_arn | Validated certificate ARN |
| config | Resolved configuration summary |

## Notes

- **DNS Validation**: Preferred method, fully automated with Route 53
- **CloudFront**: Requires certificate in us-east-1 region
- **Wildcard**: Automatically included unless explicitly disabled
- **Validation Timeout**: Default 45 minutes, increase for slow DNS propagation
- **Certificate Transparency**: Enabled by default for security
