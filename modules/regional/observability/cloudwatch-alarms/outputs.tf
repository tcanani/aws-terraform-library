# =============================================================================
# CloudWatch Alarms Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# ALB Alarms
# -----------------------------------------------------------------------------

output "alb_alarm_arns" {
  description = "Map of ALB alarm ARNs"
  value = merge(
    { for k, v in aws_cloudwatch_metric_alarm.alb_5xx : "${k}-5xx" => v.arn },
    { for k, v in aws_cloudwatch_metric_alarm.alb_response_time : "${k}-response-time" => v.arn },
    { for k, v in aws_cloudwatch_metric_alarm.alb_unhealthy_hosts : "${k}-unhealthy-hosts" => v.arn }
  )
}

# -----------------------------------------------------------------------------
# EC2 Alarms
# -----------------------------------------------------------------------------

output "ec2_alarm_arns" {
  description = "Map of EC2 alarm ARNs"
  value = merge(
    { for k, v in aws_cloudwatch_metric_alarm.ec2_cpu_high : "${k}-cpu-high" => v.arn },
    { for k, v in aws_cloudwatch_metric_alarm.ec2_cpu_low : "${k}-cpu-low" => v.arn }
  )
}

# -----------------------------------------------------------------------------
# RDS Alarms
# -----------------------------------------------------------------------------

output "rds_alarm_arns" {
  description = "Map of RDS alarm ARNs"
  value = merge(
    { for k, v in aws_cloudwatch_metric_alarm.rds_cpu_high : "${k}-cpu-high" => v.arn },
    { for k, v in aws_cloudwatch_metric_alarm.rds_connections : "${k}-connections" => v.arn }
  )
}

# -----------------------------------------------------------------------------
# ElastiCache Alarms
# -----------------------------------------------------------------------------

output "elasticache_alarm_arns" {
  description = "Map of ElastiCache alarm ARNs"
  value = merge(
    { for k, v in aws_cloudwatch_metric_alarm.elasticache_cpu_high : "${k}-cpu-high" => v.arn },
    { for k, v in aws_cloudwatch_metric_alarm.elasticache_memory_high : "${k}-memory-high" => v.arn }
  )
}

# -----------------------------------------------------------------------------
# Custom Alarms
# -----------------------------------------------------------------------------

output "custom_alarm_arns" {
  description = "Map of custom alarm ARNs"
  value       = { for k, v in aws_cloudwatch_metric_alarm.custom : k => v.arn }
}

# -----------------------------------------------------------------------------
# All Alarms
# -----------------------------------------------------------------------------

output "all_alarm_arns" {
  description = "List of all alarm ARNs"
  value = concat(
    values({ for k, v in aws_cloudwatch_metric_alarm.alb_5xx : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.alb_response_time : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.alb_unhealthy_hosts : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.ec2_cpu_high : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.ec2_cpu_low : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.rds_cpu_high : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.rds_connections : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.elasticache_cpu_high : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.elasticache_memory_high : k => v.arn }),
    values({ for k, v in aws_cloudwatch_metric_alarm.custom : k => v.arn })
  )
}

# -----------------------------------------------------------------------------
# Summary
# -----------------------------------------------------------------------------

output "id" {
  description = "Module identifier"
  value       = local.name_prefix
}

output "arn" {
  description = "First alarm ARN (for compatibility)"
  value       = length(aws_cloudwatch_metric_alarm.custom) > 0 ? values(aws_cloudwatch_metric_alarm.custom)[0].arn : null
}

output "name" {
  description = "Module name prefix"
  value       = local.name_prefix
}

output "config" {
  description = "Resolved configuration summary"
  value = {
    tier = var.tier
    alarm_count = length(concat(
      values(aws_cloudwatch_metric_alarm.alb_5xx),
      values(aws_cloudwatch_metric_alarm.alb_response_time),
      values(aws_cloudwatch_metric_alarm.alb_unhealthy_hosts),
      values(aws_cloudwatch_metric_alarm.ec2_cpu_high),
      values(aws_cloudwatch_metric_alarm.ec2_cpu_low),
      values(aws_cloudwatch_metric_alarm.rds_cpu_high),
      values(aws_cloudwatch_metric_alarm.rds_connections),
      values(aws_cloudwatch_metric_alarm.elasticache_cpu_high),
      values(aws_cloudwatch_metric_alarm.elasticache_memory_high),
      values(aws_cloudwatch_metric_alarm.custom)
    ))
    has_alarm_actions = length(var.alarm_actions) > 0
  }
}
