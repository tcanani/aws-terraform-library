# =============================================================================
# WAF Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Web ACL
# -----------------------------------------------------------------------------

output "id" {
  description = "Web ACL ID"
  value       = aws_wafv2_web_acl.this.id
}

output "arn" {
  description = "Web ACL ARN"
  value       = aws_wafv2_web_acl.this.arn
}

output "name" {
  description = "Web ACL name"
  value       = aws_wafv2_web_acl.this.name
}

output "web_acl_id" {
  description = "Web ACL ID (alias)"
  value       = aws_wafv2_web_acl.this.id
}

output "web_acl_arn" {
  description = "Web ACL ARN (alias)"
  value       = aws_wafv2_web_acl.this.arn
}

output "capacity" {
  description = "Web ACL capacity units used"
  value       = aws_wafv2_web_acl.this.capacity
}

# -----------------------------------------------------------------------------
# IP Sets
# -----------------------------------------------------------------------------

output "ip_allowlist_arn" {
  description = "IP allowlist ARN"
  value       = local.has_ip_allowlist ? aws_wafv2_ip_set.allowlist[0].arn : null
}

output "ip_blocklist_arn" {
  description = "IP blocklist ARN"
  value       = local.has_ip_blocklist ? aws_wafv2_ip_set.blocklist[0].arn : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this WAF"
  value = {
    tier                    = var.tier
    scope                   = var.scope
    default_action          = var.default_action
    enable_common_rules     = local.enable_common_rules
    enable_known_bad_inputs = local.enable_known_bad_inputs
    enable_sql_injection    = local.enable_sql_injection
    enable_bot_control      = local.enable_bot_control
    enable_rate_limiting    = local.enable_rate_limiting
    rate_limit              = local.rate_limit
    logging_enabled         = local.logging_enabled
    associated_resources    = length(var.resource_arns)
  }
}
