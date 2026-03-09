# =============================================================================
# WordPress HA Standard - Outputs
# =============================================================================

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.id
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.alb.dns_name
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = module.cdn.domain_name
}

output "wordpress_url" {
  description = "WordPress URL"
  value       = local.wp_url
}

output "wp_admin_url" {
  description = "WordPress admin URL"
  value       = "${local.wp_url}/wp-admin"
}

output "database_endpoint" {
  description = "RDS endpoint"
  value       = module.rds.config.endpoint
}

output "efs_id" {
  description = "EFS file system ID"
  value       = module.efs.id
}

output "waf_web_acl_arn" {
  description = "WAF Web ACL ARN"
  value       = module.waf.arn
}

output "backup_vault_arn" {
  description = "Backup vault ARN"
  value       = module.backup_vault.arn
}

output "alarm_sns_topic_arn" {
  description = "SNS topic ARN for alarms"
  value       = module.sns_alarms.arn
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.asg.name
}
