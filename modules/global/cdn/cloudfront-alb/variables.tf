# =============================================================================
# CloudFront ALB Module - Variables
# =============================================================================

# -----------------------------------------------------------------------------
# Required Variables
# -----------------------------------------------------------------------------

variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name (dev/staging/production)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be one of: dev, staging, production"
  }
}

variable "alb_domain_name" {
  description = "ALB domain name (DNS name)"
  type        = string
}

# -----------------------------------------------------------------------------
# Tier Configuration
# -----------------------------------------------------------------------------

variable "tier" {
  description = "Preset tier (starter/standard/enterprise) or null for custom"
  type        = string
  default     = null

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Domain Configuration
# -----------------------------------------------------------------------------

variable "aliases" {
  description = "List of CNAMEs (alternate domain names)"
  type        = list(string)
  default     = []
}

variable "certificate_arn" {
  description = "ACM certificate ARN (must be in us-east-1)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Origin Configuration
# -----------------------------------------------------------------------------

variable "origin_protocol_policy" {
  description = "Origin protocol policy: http-only, https-only, or match-viewer"
  type        = string
  default     = "https-only"

  validation {
    condition     = contains(["http-only", "https-only", "match-viewer"], var.origin_protocol_policy)
    error_message = "Origin protocol policy must be http-only, https-only, or match-viewer"
  }
}

variable "origin_ssl_protocols" {
  description = "SSL/TLS protocols for origin"
  type        = list(string)
  default     = ["TLSv1.2"]
}

variable "origin_read_timeout" {
  description = "Origin read timeout in seconds"
  type        = number
  default     = 30
}

variable "origin_keepalive_timeout" {
  description = "Origin keepalive timeout in seconds"
  type        = number
  default     = 5
}

variable "origin_custom_headers" {
  description = "Custom headers to send to origin"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Cache Behavior
# -----------------------------------------------------------------------------

variable "default_cache_policy_id" {
  description = "Cache policy ID for default behavior (use managed policy ID or null for custom)"
  type        = string
  default     = null # Will use CachingDisabled by default for dynamic content
}

variable "default_origin_request_policy_id" {
  description = "Origin request policy ID for default behavior"
  type        = string
  default     = null # Will use AllViewer by default
}

variable "default_response_headers_policy_id" {
  description = "Response headers policy ID for default behavior"
  type        = string
  default     = null
}

variable "viewer_protocol_policy" {
  description = "Viewer protocol policy: allow-all, https-only, redirect-to-https"
  type        = string
  default     = "redirect-to-https"

  validation {
    condition     = contains(["allow-all", "https-only", "redirect-to-https"], var.viewer_protocol_policy)
    error_message = "Viewer protocol policy must be allow-all, https-only, or redirect-to-https"
  }
}

variable "allowed_methods" {
  description = "Allowed HTTP methods"
  type        = list(string)
  default     = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
}

variable "cached_methods" {
  description = "Cached HTTP methods"
  type        = list(string)
  default     = ["GET", "HEAD"]
}

variable "compress" {
  description = "Enable automatic compression"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# S3 Origins (Static Content)
# -----------------------------------------------------------------------------

variable "s3_origins" {
  description = "S3 bucket origins for static content (served via OAC)"
  type = list(object({
    domain_name              = string # S3 bucket regional domain name
    origin_id                = string # Custom origin ID (e.g., "static-assets")
    origin_path              = optional(string, "")
    origin_access_control_id = optional(string) # If null, module creates OAC automatically
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Additional Cache Behaviors
# -----------------------------------------------------------------------------

variable "ordered_cache_behaviors" {
  description = "Additional cache behaviors (ordered by priority)"
  type = list(object({
    path_pattern               = string
    target_origin_id           = optional(string) # Origin ID to route to (defaults to ALB)
    cache_policy_id            = optional(string)
    origin_request_policy_id   = optional(string)
    response_headers_policy_id = optional(string)
    viewer_protocol_policy     = optional(string, "redirect-to-https")
    allowed_methods            = optional(list(string), ["GET", "HEAD"])
    cached_methods             = optional(list(string), ["GET", "HEAD"])
    compress                   = optional(bool, true)
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Lambda@Edge Associations
# -----------------------------------------------------------------------------

variable "lambda_function_associations" {
  description = "Lambda@Edge function associations for default cache behavior"
  type = list(object({
    event_type   = string # viewer-request, viewer-response, origin-request, origin-response
    lambda_arn   = string # Must be qualified ARN (with version)
    include_body = optional(bool, false)
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Security
# -----------------------------------------------------------------------------

variable "web_acl_id" {
  description = "WAF Web ACL ID (must be created in us-east-1 for CloudFront)"
  type        = string
  default     = null
}

variable "minimum_protocol_version" {
  description = "Minimum TLS version: TLSv1.2_2021 (recommended), TLSv1.2_2019, TLSv1.2_2018"
  type        = string
  default     = "TLSv1.2_2021"
}

# -----------------------------------------------------------------------------
# Price Class
# -----------------------------------------------------------------------------

variable "price_class" {
  description = "CloudFront price class (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.price_class == null || contains(["PriceClass_All", "PriceClass_200", "PriceClass_100"], var.price_class)
    error_message = "Price class must be PriceClass_All, PriceClass_200, or PriceClass_100"
  }
}

# -----------------------------------------------------------------------------
# Geo Restrictions
# -----------------------------------------------------------------------------

variable "geo_restriction_type" {
  description = "Geo restriction type: none, whitelist, or blacklist"
  type        = string
  default     = "none"

  validation {
    condition     = contains(["none", "whitelist", "blacklist"], var.geo_restriction_type)
    error_message = "Geo restriction type must be none, whitelist, or blacklist"
  }
}

variable "geo_restriction_locations" {
  description = "Country codes for geo restriction (ISO 3166-1 alpha-2)"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

variable "logging_enabled" {
  description = "Enable access logging (overrides tier default)"
  type        = bool
  default     = null
}

variable "logging_bucket" {
  description = "S3 bucket for access logs (must have proper ACL)"
  type        = string
  default     = null
}

variable "logging_prefix" {
  description = "Prefix for log files"
  type        = string
  default     = "cloudfront/"
}

variable "logging_include_cookies" {
  description = "Include cookies in logs"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Other Settings
# -----------------------------------------------------------------------------

variable "enabled" {
  description = "Enable the distribution"
  type        = bool
  default     = true
}

variable "is_ipv6_enabled" {
  description = "Enable IPv6"
  type        = bool
  default     = true
}

variable "comment" {
  description = "Distribution comment"
  type        = string
  default     = null
}

variable "default_root_object" {
  description = "Default root object"
  type        = string
  default     = null
}

variable "http_version" {
  description = "Maximum HTTP version: http1.1, http2, http2and3, http3"
  type        = string
  default     = "http2and3"
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
