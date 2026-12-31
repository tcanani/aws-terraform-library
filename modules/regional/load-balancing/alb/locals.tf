# =============================================================================
# ALB Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      idle_timeout               = 60
      enable_deletion_protection = false
      ssl_policy                 = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
      enable_access_logs         = false
    }
    starter = {
      idle_timeout               = 60
      enable_deletion_protection = false
      ssl_policy                 = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
      enable_access_logs         = false
    }
    standard = {
      idle_timeout               = 60
      enable_deletion_protection = true
      ssl_policy                 = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
      enable_access_logs         = false
    }
    enterprise = {
      idle_timeout               = 120
      enable_deletion_protection = true
      ssl_policy                 = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
      enable_access_logs         = true
    }
  }

  defaults = {
    idle_timeout               = 60
    enable_deletion_protection = false
    ssl_policy                 = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
    enable_access_logs         = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  idle_timeout               = coalesce(var.idle_timeout, local.tier_config.idle_timeout)
  enable_deletion_protection = coalesce(var.enable_deletion_protection, local.tier_config.enable_deletion_protection)
  ssl_policy                 = coalesce(var.ssl_policy, local.tier_config.ssl_policy)
  enable_access_logs         = coalesce(var.enable_access_logs, local.tier_config.enable_access_logs)

  # ---------------------------------------------------------------------------
  # Listener Configuration
  # ---------------------------------------------------------------------------
  create_https_listener = var.enable_https && var.certificate_arn != null
  create_http_listener  = var.enable_http

  # HTTP to HTTPS redirect only if both are enabled
  http_redirect_to_https = var.http_to_https_redirect && local.create_https_listener && local.create_http_listener

  # ---------------------------------------------------------------------------
  # Access Logs
  # ---------------------------------------------------------------------------
  access_logs_enabled = local.enable_access_logs && var.access_logs_bucket != null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  alb_name    = "${local.name_prefix}-alb"

  # AWS allows 32 characters and no hyphen at the end. The hash keeps two long
  # names that start alike from becoming the same.
  alb_name_short = length(local.alb_name) <= 32 ? local.alb_name : "${trimsuffix(substr(local.alb_name, 0, 27), "-")}-${substr(sha256(local.alb_name), 0, 4)}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "alb"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
