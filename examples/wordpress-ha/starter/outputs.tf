# =============================================================================
# WordPress HA Starter - Outputs
# =============================================================================

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.id
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.alb.dns_name
}

output "wordpress_url" {
  description = "WordPress URL"
  value       = "http://${module.alb.dns_name}"
}

output "wp_admin_url" {
  description = "WordPress admin URL"
  value       = "http://${module.alb.dns_name}/wp-admin"
}

output "database_endpoint" {
  description = "RDS endpoint"
  value       = module.rds.config.endpoint
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.asg.name
}
