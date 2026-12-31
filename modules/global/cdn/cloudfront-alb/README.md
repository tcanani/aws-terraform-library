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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/cdn/cloudfront-alb?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  alb_domain_name = module.alb.dns_name
}
```

### Standard Tier with Custom Domain

```hcl
module "cdn" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/cdn/cloudfront-alb?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/cdn/cloudfront-alb?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/cdn/cloudfront-alb?ref=main"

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

## Notes

- **Certificate Region**: ACM certificates for CloudFront MUST be in us-east-1
- **WAF Region**: WAF Web ACL for CloudFront MUST be created in us-east-1
- **ALB Origin**: Uses CachingDisabled policy by default for dynamic content
- **Custom Headers**: Use origin custom headers to verify requests come from CloudFront
- **HTTP/3**: Enabled by default (http2and3) for better performance
- **Invalidation**: Use `aws cloudfront create-invalidation` to clear cache

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| alb_domain_name | ALB domain name (DNS name) | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| aliases | List of CNAMEs (alternate domain names) | `list(string)` | `[]` | no |
| allowed_methods | Allowed HTTP methods | `list(string)` | <pre>[<br/>  "DELETE",<br/>  "GET",<br/>  "HEAD",<br/>  "OPTIONS",<br/>  "PATCH",<br/>  "POST",<br/>  "PUT"<br/>]</pre> | no |
| cached_methods | Cached HTTP methods | `list(string)` | <pre>[<br/>  "GET",<br/>  "HEAD"<br/>]</pre> | no |
| certificate_arn | ACM certificate ARN (must be in us-east-1) | `string` | `null` | no |
| comment | Distribution comment | `string` | `null` | no |
| compress | Enable automatic compression | `bool` | `true` | no |
| default_cache_policy_id | Cache policy ID for default behavior (use managed policy ID or null for custom) | `string` | `null` | no |
| default_origin_request_policy_id | Origin request policy ID for default behavior | `string` | `null` | no |
| default_response_headers_policy_id | Response headers policy ID for default behavior | `string` | `null` | no |
| default_root_object | Default root object | `string` | `null` | no |
| enabled | Enable the distribution | `bool` | `true` | no |
| geo_restriction_locations | Country codes for geo restriction (ISO 3166-1 alpha-2) | `list(string)` | `[]` | no |
| geo_restriction_type | Geo restriction type: none, whitelist, or blacklist | `string` | `"none"` | no |
| http_version | Maximum HTTP version: http1.1, http2, http2and3, http3 | `string` | `"http2and3"` | no |
| is_ipv6_enabled | Enable IPv6 | `bool` | `true` | no |
| lambda_function_associations | Lambda@Edge function associations for default cache behavior | <pre>list(object({<br/>    event_type   = string # viewer-request, viewer-response, origin-request, origin-response<br/>    lambda_arn   = string # Must be qualified ARN (with version)<br/>    include_body = optional(bool, false)<br/>  }))</pre> | `[]` | no |
| logging_bucket | S3 bucket for access logs (must have proper ACL) | `string` | `null` | no |
| logging_enabled | Enable access logging (overrides tier default) | `bool` | `null` | no |
| logging_include_cookies | Include cookies in logs | `bool` | `false` | no |
| logging_prefix | Prefix for log files | `string` | `"cloudfront/"` | no |
| minimum_protocol_version | Minimum TLS version: TLSv1.2_2021 (recommended), TLSv1.2_2019, TLSv1.2_2018 | `string` | `"TLSv1.2_2021"` | no |
| ordered_cache_behaviors | Additional cache behaviors (ordered by priority) | <pre>list(object({<br/>    path_pattern               = string<br/>    target_origin_id           = optional(string) # Origin ID to route to (defaults to ALB)<br/>    cache_policy_id            = optional(string)<br/>    origin_request_policy_id   = optional(string)<br/>    response_headers_policy_id = optional(string)<br/>    viewer_protocol_policy     = optional(string, "redirect-to-https")<br/>    allowed_methods            = optional(list(string), ["GET", "HEAD"])<br/>    cached_methods             = optional(list(string), ["GET", "HEAD"])<br/>    compress                   = optional(bool, true)<br/>  }))</pre> | `[]` | no |
| origin_custom_headers | Custom headers to send to origin | <pre>list(object({<br/>    name  = string<br/>    value = string<br/>  }))</pre> | `[]` | no |
| origin_keepalive_timeout | Origin keepalive timeout in seconds | `number` | `5` | no |
| origin_protocol_policy | Origin protocol policy: http-only, https-only, or match-viewer | `string` | `"https-only"` | no |
| origin_read_timeout | Origin read timeout in seconds | `number` | `30` | no |
| origin_ssl_protocols | SSL/TLS protocols for origin | `list(string)` | <pre>[<br/>  "TLSv1.2"<br/>]</pre> | no |
| price_class | CloudFront price class (overrides tier default) | `string` | `null` | no |
| s3_origins | S3 bucket origins for static content (served via OAC) | <pre>list(object({<br/>    domain_name              = string # S3 bucket regional domain name<br/>    origin_id                = string # Custom origin ID (e.g., "static-assets")<br/>    origin_path              = optional(string, "")<br/>    origin_access_control_id = optional(string) # If null, module creates OAC automatically<br/>  }))</pre> | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| viewer_protocol_policy | Viewer protocol policy: allow-all, https-only, redirect-to-https | `string` | `"redirect-to-https"` | no |
| web_acl_id | WAF Web ACL ID (must be created in us-east-1 for CloudFront) | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| aliases | Distribution CNAMEs |
| arn | Distribution ARN |
| config | Resolved configuration for this distribution |
| distribution_id | Distribution ID (alias) |
| domain_name | Distribution domain name |
| etag | Current version of the distribution |
| hosted_zone_id | CloudFront Route 53 zone ID |
| id | Distribution ID |
| name | Distribution domain name |
| oac_id | Origin Access Control ID for S3 bucket policy |
| status | Distribution status |
| url | Distribution URL |
<!-- END_TF_DOCS -->
