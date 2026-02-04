# CloudFront ALB Module

Terraform module for creating Amazon CloudFront distributions with an Application Load Balancer origin, supporting tier-based configuration, caching policies, and WAF integration.

## Features

- **Tier-based Configuration**: Preset configurations for price class and logging
- **ALB Origin**: Optimized for dynamic content from ALB
- **Managed Policies**: Uses AWS managed cache and origin request policies
- **Custom Domains**: Support for custom domain names with ACM certificates
- **WAF Integration**: Optional WAF Web ACL attachment
- **Geo Restrictions**: Whitelist or blacklist countries
- **Access Logging**: Optional S3 access logging

## Usage

### Basic (Starter Tier)

```hcl
module "cdn" {
  source = "path/to/modules/global/cdn/cloudfront-alb"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  alb_domain_name = module.alb.dns_name
}
```

### Standard Tier with Custom Domain

```hcl
module "cdn" {
  source = "path/to/modules/global/cdn/cloudfront-alb"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  alb_domain_name = module.alb.dns_name

  # Custom domain
  aliases         = ["www.example.com", "example.com"]
  certificate_arn = module.certificate.arn

  # Access logging
  logging_bucket = module.log_bucket.bucket_domain_name
  logging_prefix = "cloudfront/myapp/"
}
```

### Enterprise with WAF and Geo Restrictions

```hcl
module "cdn" {
  source = "path/to/modules/global/cdn/cloudfront-alb"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  alb_domain_name = module.alb.dns_name

  # Custom domain
  aliases         = ["www.example.com"]
  certificate_arn = module.certificate.arn

  # WAF
  web_acl_id = module.waf.web_acl_arn

  # Geo restrictions
  geo_restriction_type      = "blacklist"
  geo_restriction_locations = ["RU", "CN", "KP"]

  # Custom origin header for ALB verification
  origin_custom_headers = [
    {
      name  = "X-Custom-Header"
      value = "secret-value"
    }
  ]

  # Logging
  logging_bucket = module.log_bucket.bucket_domain_name
}
```

### With Static Assets Caching

```hcl
module "cdn" {
  source = "path/to/modules/global/cdn/cloudfront-alb"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  alb_domain_name = module.alb.dns_name
  aliases         = ["www.example.com"]
  certificate_arn = module.certificate.arn

  # Cache static assets
  ordered_cache_behaviors = [
    {
      path_pattern    = "/static/*"
      cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6" # CachingOptimized
    },
    {
      path_pattern    = "/assets/*"
      cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6" # CachingOptimized
    }
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Price Class | PriceClass_100 | PriceClass_200 | PriceClass_All |
| Edge Locations | US, CA, EU | + Asia, ME, Africa | All locations |
| Logging | No | Yes | Yes |

### Price Class Coverage

- **PriceClass_100**: United States, Canada, Europe, Israel
- **PriceClass_200**: + Hong Kong, Philippines, South Korea, Singapore, Taiwan, Japan, India, South Africa, Kenya, Middle East
- **PriceClass_All**: All CloudFront edge locations (includes South America, Australia)

## AWS Managed Cache Policies

| Policy | Use Case | ID |
|--------|----------|-----|
| CachingDisabled | Dynamic content (default) | `4135ea2d-6df8-44a3-9df3-4b5a84be39ad` |
| CachingOptimized | Static assets | `658327ea-f89d-4fab-a63d-7e88639e58f6` |
| Amplify | AWS Amplify apps | `2e54312d-136d-493c-8eb9-b001f22f67d2` |

## AWS Managed Origin Request Policies

| Policy | Use Case | ID |
|--------|----------|-----|
| AllViewer | Pass all viewer headers (default) | `216adef6-5c7f-47e4-b989-5492eafa07d3` |
| AllViewerExceptHostHeader | Pass headers except Host | `b689b0a8-53d0-40ab-baf2-68738e2966ac` |
| CORS-CustomOrigin | CORS for custom origins | `59781a5b-3903-41f3-afcb-af62929ccde1` |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix for all resources | `string` | n/a | yes |
| environment | Environment name | `string` | n/a | yes |
| alb_domain_name | ALB domain name (DNS name) | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| aliases | List of CNAMEs | `list(string)` | `[]` | no |
| certificate_arn | ACM certificate ARN (us-east-1) | `string` | `null` | no |
| origin_protocol_policy | Origin protocol policy | `string` | `"https-only"` | no |
| origin_ssl_protocols | SSL/TLS protocols for origin | `list(string)` | `["TLSv1.2"]` | no |
| origin_read_timeout | Origin read timeout (seconds) | `number` | `30` | no |
| origin_custom_headers | Custom headers to send to origin | `list(object)` | `[]` | no |
| default_cache_policy_id | Cache policy ID | `string` | `null` | no |
| default_origin_request_policy_id | Origin request policy ID | `string` | `null` | no |
| viewer_protocol_policy | Viewer protocol policy | `string` | `"redirect-to-https"` | no |
| allowed_methods | Allowed HTTP methods | `list(string)` | All methods | no |
| cached_methods | Cached HTTP methods | `list(string)` | `["GET", "HEAD"]` | no |
| compress | Enable compression | `bool` | `true` | no |
| ordered_cache_behaviors | Additional cache behaviors | `list(object)` | `[]` | no |
| web_acl_id | WAF Web ACL ID | `string` | `null` | no |
| minimum_protocol_version | Minimum TLS version | `string` | `"TLSv1.2_2021"` | no |
| price_class | CloudFront price class | `string` | `null` | no |
| geo_restriction_type | Geo restriction type | `string` | `"none"` | no |
| geo_restriction_locations | Country codes | `list(string)` | `[]` | no |
| logging_enabled | Enable access logging | `bool` | `null` | no |
| logging_bucket | S3 bucket for logs | `string` | `null` | no |
| logging_prefix | Log file prefix | `string` | `"cloudfront/"` | no |
| http_version | Maximum HTTP version | `string` | `"http2and3"` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Distribution ID |
| arn | Distribution ARN |
| name | Distribution domain name |
| distribution_id | Distribution ID (alias) |
| domain_name | Distribution domain name |
| hosted_zone_id | Route 53 zone ID |
| etag | Current version |
| status | Distribution status |
| url | Distribution URL |
| aliases | Distribution CNAMEs |
| config | Resolved configuration summary |

## Notes

- **Certificate Region**: ACM certificates for CloudFront MUST be in us-east-1
- **WAF Region**: WAF Web ACL for CloudFront MUST be created in us-east-1
- **ALB Origin**: Uses CachingDisabled policy by default for dynamic content
- **Custom Headers**: Use origin custom headers to verify requests come from CloudFront
- **HTTP/3**: Enabled by default (http2and3) for better performance
- **Invalidation**: Use `aws cloudfront create-invalidation` to clear cache
