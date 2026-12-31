# =============================================================================
# CloudWatch Dashboard Module - Locals
# =============================================================================

data "aws_region" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  dashboard_name = "${var.name}-${var.environment}"
  region         = data.aws_region.current.region

  # ---------------------------------------------------------------------------
  # Widget Row Positioning
  # ---------------------------------------------------------------------------
  # Each row is 6 units high, each widget is typically 6 or 12 units wide

  # Row 0: ALB widgets
  alb_row = 0

  # Row 1: EC2 widgets
  ec2_row = var.alb_config.enabled ? 6 : 0

  # Row 2: RDS widgets
  rds_row = (var.alb_config.enabled ? 6 : 0) + (var.ec2_config.enabled ? 6 : 0)

  # Row 3: ElastiCache widgets
  elasticache_row = (var.alb_config.enabled ? 6 : 0) + (var.ec2_config.enabled ? 6 : 0) + (var.rds_config.enabled ? 6 : 0)

  # ---------------------------------------------------------------------------
  # ALB Widgets
  # ---------------------------------------------------------------------------
  # Using flatten + range pattern to avoid "Inconsistent conditional result
  # types" errors. range(1) iterates once (creates widgets), range(0) iterates
  # zero times (creates empty list). No type mismatch.
  alb_widgets = flatten([for _ in range(var.alb_config.enabled && var.alb_config.alb_arn_suffix != null ? 1 : 0) : [
    {
      type   = "metric"
      x      = 0
      y      = local.alb_row
      width  = 8
      height = 6
      properties = {
        title  = "ALB Requests"
        region = local.region
        metrics = [
          ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_config.alb_arn_suffix, { stat = "Sum", period = 60 }]
        ]
        view = "timeSeries"
      }
    },
    {
      type   = "metric"
      x      = 8
      y      = local.alb_row
      width  = 8
      height = 6
      properties = {
        title  = "ALB Response Time"
        region = local.region
        metrics = [
          ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_config.alb_arn_suffix, { stat = "Average", period = 60 }],
          ["...", { stat = "p99", period = 60 }]
        ]
        view = "timeSeries"
      }
    },
    {
      type   = "metric"
      x      = 16
      y      = local.alb_row
      width  = 8
      height = 6
      properties = {
        title  = "ALB HTTP Errors"
        region = local.region
        metrics = [
          ["AWS/ApplicationELB", "HTTPCode_Target_4XX_Count", "LoadBalancer", var.alb_config.alb_arn_suffix, { stat = "Sum", period = 60, color = "#ff7f0e" }],
          [".", "HTTPCode_Target_5XX_Count", ".", ".", { stat = "Sum", period = 60, color = "#d62728" }]
        ]
        view = "timeSeries"
      }
    }
  ]])

  # ---------------------------------------------------------------------------
  # EC2/ASG Widgets
  # ---------------------------------------------------------------------------
  ec2_widgets = flatten([for _ in range(var.ec2_config.enabled && var.ec2_config.autoscaling_group_name != null ? 1 : 0) : [
    {
      type   = "metric"
      x      = 0
      y      = local.ec2_row
      width  = 8
      height = 6
      properties = {
        title  = "EC2 CPU Utilization"
        region = local.region
        metrics = [
          ["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", var.ec2_config.autoscaling_group_name, { stat = "Average", period = 60 }]
        ]
        view = "timeSeries"
        annotations = {
          horizontal = [
            { value = 80, label = "High", color = "#ff7f0e" },
            { value = 90, label = "Critical", color = "#d62728" }
          ]
        }
      }
    },
    {
      type   = "metric"
      x      = 8
      y      = local.ec2_row
      width  = 8
      height = 6
      properties = {
        title  = "ASG Instance Count"
        region = local.region
        metrics = [
          ["AWS/AutoScaling", "GroupDesiredCapacity", "AutoScalingGroupName", var.ec2_config.autoscaling_group_name, { stat = "Average", period = 60 }],
          [".", "GroupInServiceInstances", ".", ".", { stat = "Average", period = 60 }]
        ]
        view = "timeSeries"
      }
    },
    {
      type   = "metric"
      x      = 16
      y      = local.ec2_row
      width  = 8
      height = 6
      properties = {
        title  = "EC2 Network"
        region = local.region
        metrics = [
          ["AWS/EC2", "NetworkIn", "AutoScalingGroupName", var.ec2_config.autoscaling_group_name, { stat = "Average", period = 60 }],
          [".", "NetworkOut", ".", ".", { stat = "Average", period = 60 }]
        ]
        view = "timeSeries"
      }
    }
  ]])

  # ---------------------------------------------------------------------------
  # RDS Widgets
  # ---------------------------------------------------------------------------
  rds_dimension_name  = var.rds_config.db_cluster_identifier != null ? "DBClusterIdentifier" : "DBInstanceIdentifier"
  rds_dimension_value = try(coalesce(var.rds_config.db_cluster_identifier, var.rds_config.db_instance_identifier), "")

  rds_widgets = flatten([for _ in range(var.rds_config.enabled && local.rds_dimension_value != "" ? 1 : 0) : [
    {
      type   = "metric"
      x      = 0
      y      = local.rds_row
      width  = 8
      height = 6
      properties = {
        title  = "RDS CPU Utilization"
        region = local.region
        metrics = [
          ["AWS/RDS", "CPUUtilization", local.rds_dimension_name, local.rds_dimension_value, { stat = "Average", period = 60 }]
        ]
        view = "timeSeries"
        annotations = {
          horizontal = [
            { value = 80, label = "High", color = "#ff7f0e" }
          ]
        }
      }
    },
    {
      type   = "metric"
      x      = 8
      y      = local.rds_row
      width  = 8
      height = 6
      properties = {
        title  = "RDS Connections"
        region = local.region
        metrics = [
          ["AWS/RDS", "DatabaseConnections", local.rds_dimension_name, local.rds_dimension_value, { stat = "Average", period = 60 }]
        ]
        view = "timeSeries"
      }
    },
    {
      type   = "metric"
      x      = 16
      y      = local.rds_row
      width  = 8
      height = 6
      properties = {
        title  = "RDS Read/Write Latency"
        region = local.region
        metrics = [
          ["AWS/RDS", "ReadLatency", local.rds_dimension_name, local.rds_dimension_value, { stat = "Average", period = 60 }],
          [".", "WriteLatency", ".", ".", { stat = "Average", period = 60 }]
        ]
        view = "timeSeries"
      }
    }
  ]])

  # ---------------------------------------------------------------------------
  # ElastiCache Widgets
  # ---------------------------------------------------------------------------
  elasticache_widgets = flatten([for _ in range(var.elasticache_config.enabled && var.elasticache_config.replication_group_id != null ? 1 : 0) : [
    {
      type   = "metric"
      x      = 0
      y      = local.elasticache_row
      width  = 8
      height = 6
      properties = {
        title  = "Redis CPU Utilization"
        region = local.region
        metrics = [
          ["AWS/ElastiCache", "CPUUtilization", "ReplicationGroupId", var.elasticache_config.replication_group_id, { stat = "Average", period = 60 }]
        ]
        view = "timeSeries"
      }
    },
    {
      type   = "metric"
      x      = 8
      y      = local.elasticache_row
      width  = 8
      height = 6
      properties = {
        title  = "Redis Memory"
        region = local.region
        metrics = [
          ["AWS/ElastiCache", "DatabaseMemoryUsagePercentage", "ReplicationGroupId", var.elasticache_config.replication_group_id, { stat = "Average", period = 60 }]
        ]
        view = "timeSeries"
        annotations = {
          horizontal = [
            { value = 80, label = "High", color = "#ff7f0e" }
          ]
        }
      }
    },
    {
      type   = "metric"
      x      = 16
      y      = local.elasticache_row
      width  = 8
      height = 6
      properties = {
        title  = "Redis Cache Hits/Misses"
        region = local.region
        metrics = [
          ["AWS/ElastiCache", "CacheHits", "ReplicationGroupId", var.elasticache_config.replication_group_id, { stat = "Sum", period = 60 }],
          [".", "CacheMisses", ".", ".", { stat = "Sum", period = 60 }]
        ]
        view = "timeSeries"
      }
    }
  ]])

  # ---------------------------------------------------------------------------
  # Combine All Widgets
  # ---------------------------------------------------------------------------
  all_widgets = concat(
    local.alb_widgets,
    local.ec2_widgets,
    local.rds_widgets,
    local.elasticache_widgets,
    var.custom_widgets
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "cloudwatch-dashboard"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
