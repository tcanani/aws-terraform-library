# =============================================================================
# CloudWatch Alarms Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# ALB Alarms - 5xx Errors
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  for_each = {
    for k, v in var.alb_alarms : k => v
    if v.target_5xx_threshold != null || local.tier_config.alb_target_5xx_threshold != null
  }

  alarm_name          = "${local.name_prefix}-alb-${each.key}-5xx"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = coalesce(each.value.target_5xx_threshold, local.tier_config.alb_target_5xx_threshold)
  alarm_description   = "ALB ${each.key} target 5xx errors exceeded threshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = each.value.alb_arn_suffix
  }

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# ALB Alarms - Response Time
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "alb_response_time" {
  for_each = {
    for k, v in var.alb_alarms : k => v
    if v.target_response_time_threshold != null || local.tier_config.alb_response_time_threshold != null
  }

  alarm_name          = "${local.name_prefix}-alb-${each.key}-response-time"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Average"
  threshold           = coalesce(each.value.target_response_time_threshold, local.tier_config.alb_response_time_threshold)
  alarm_description   = "ALB ${each.key} response time exceeded threshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = each.value.alb_arn_suffix
  }

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# ALB Alarms - Unhealthy Hosts
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "alb_unhealthy_hosts" {
  for_each = {
    for k, v in var.alb_alarms : k => v
    if v.unhealthy_host_threshold != null || local.tier_config.alb_unhealthy_host_threshold != null
  }

  alarm_name          = "${local.name_prefix}-alb-${each.key}-unhealthy-hosts"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Average"
  threshold           = coalesce(each.value.unhealthy_host_threshold, local.tier_config.alb_unhealthy_host_threshold)
  alarm_description   = "ALB ${each.key} has unhealthy hosts"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = each.value.alb_arn_suffix
    TargetGroup  = each.value.target_group_arn_suffix
  }

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# EC2/ASG Alarms - CPU High
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "ec2_cpu_high" {
  for_each = {
    for k, v in var.ec2_alarms : k => v
    if v.cpu_high_threshold != null || local.tier_config.ec2_cpu_high_threshold != null
  }

  alarm_name          = "${local.name_prefix}-ec2-${each.key}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = coalesce(each.value.cpu_high_threshold, local.tier_config.ec2_cpu_high_threshold)
  alarm_description   = "EC2 ASG ${each.key} CPU utilization is high"
  treat_missing_data  = "missing"

  dimensions = {
    AutoScalingGroupName = each.value.autoscaling_group_name
  }

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# EC2/ASG Alarms - CPU Low
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "ec2_cpu_low" {
  for_each = {
    for k, v in var.ec2_alarms : k => v
    if v.cpu_low_threshold != null || local.tier_config.ec2_cpu_low_threshold != null
  }

  alarm_name          = "${local.name_prefix}-ec2-${each.key}-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = coalesce(each.value.cpu_low_threshold, local.tier_config.ec2_cpu_low_threshold)
  alarm_description   = "EC2 ASG ${each.key} CPU utilization is low"
  treat_missing_data  = "missing"

  dimensions = {
    AutoScalingGroupName = each.value.autoscaling_group_name
  }

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# RDS Alarms - CPU High
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "rds_cpu_high" {
  for_each = {
    for k, v in var.rds_alarms : k => v
    if v.cpu_high_threshold != null || local.tier_config.rds_cpu_high_threshold != null
  }

  alarm_name          = "${local.name_prefix}-rds-${each.key}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = coalesce(each.value.cpu_high_threshold, local.tier_config.rds_cpu_high_threshold)
  alarm_description   = "RDS ${each.key} CPU utilization is high"
  treat_missing_data  = "missing"

  dimensions = each.value.db_cluster_identifier != null ? {
    DBClusterIdentifier = each.value.db_cluster_identifier
    } : {
    DBInstanceIdentifier = each.value.db_instance_identifier
  }

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# RDS Alarms - Database Connections
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "rds_connections" {
  for_each = {
    for k, v in var.rds_alarms : k => v
    if v.connections_threshold != null || local.tier_config.rds_connections_threshold != null
  }

  alarm_name          = "${local.name_prefix}-rds-${each.key}-connections"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = coalesce(each.value.connections_threshold, local.tier_config.rds_connections_threshold)
  alarm_description   = "RDS ${each.key} connection count is high"
  treat_missing_data  = "missing"

  dimensions = each.value.db_cluster_identifier != null ? {
    DBClusterIdentifier = each.value.db_cluster_identifier
    } : {
    DBInstanceIdentifier = each.value.db_instance_identifier
  }

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# ElastiCache Alarms - CPU High
# -----------------------------------------------------------------------------

# With ReplicationGroupId as the only dimension, ElastiCache publishes just a few
# metrics. CPUUtilization and DatabaseMemoryUsagePercentage are per node only.
resource "aws_cloudwatch_metric_alarm" "elasticache_cpu_high" {
  for_each = {
    for k, v in var.elasticache_alarms : k => v
    if v.cpu_high_threshold != null || local.tier_config.elasticache_cpu_high_threshold != null
  }

  alarm_name          = "${local.name_prefix}-redis-${each.key}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "EngineCPUUtilization"
  namespace           = "AWS/ElastiCache"
  period              = 300
  statistic           = "Average"
  threshold           = coalesce(each.value.cpu_high_threshold, local.tier_config.elasticache_cpu_high_threshold)
  alarm_description   = "ElastiCache ${each.key} CPU utilization is high"
  treat_missing_data  = "missing"

  dimensions = {
    ReplicationGroupId = each.value.replication_group_id
  }

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# ElastiCache Alarms - Memory High
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "elasticache_memory_high" {
  for_each = {
    for k, v in var.elasticache_alarms : k => v
    if v.memory_high_threshold != null || local.tier_config.elasticache_memory_high_threshold != null
  }

  alarm_name          = "${local.name_prefix}-redis-${each.key}-memory-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseMemoryUsageCountedForEvictPercentage"
  namespace           = "AWS/ElastiCache"
  period              = 300
  statistic           = "Average"
  threshold           = coalesce(each.value.memory_high_threshold, local.tier_config.elasticache_memory_high_threshold)
  alarm_description   = "ElastiCache ${each.key} memory usage is high"
  treat_missing_data  = "missing"

  dimensions = {
    ReplicationGroupId = each.value.replication_group_id
  }

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Custom Alarms
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "custom" {
  for_each = var.custom_alarms

  alarm_name          = "${local.name_prefix}-${each.key}"
  comparison_operator = each.value.comparison_operator
  evaluation_periods  = each.value.evaluation_periods
  metric_name         = each.value.metric_name
  namespace           = each.value.namespace
  period              = each.value.period
  statistic           = each.value.extended_statistic == null ? each.value.statistic : null
  extended_statistic  = each.value.extended_statistic
  threshold           = each.value.threshold
  alarm_description   = each.value.description != null ? each.value.description : "Custom alarm: ${each.key}"
  treat_missing_data  = each.value.treat_missing_data
  dimensions          = each.value.dimensions

  alarm_actions             = coalesce(each.value.alarm_actions, local.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, local.default_ok_actions)
  insufficient_data_actions = local.default_insufficient_data_actions

  tags = local.tags
}
