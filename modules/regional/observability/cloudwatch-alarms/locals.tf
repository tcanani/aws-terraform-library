# =============================================================================
# CloudWatch Alarms Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults - Threshold presets
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      # Very lenient thresholds for basic tier / development
      alb_target_5xx_threshold          = 100
      alb_response_time_threshold       = 5.0
      alb_unhealthy_host_threshold      = 1
      ec2_cpu_high_threshold            = 95
      ec2_cpu_low_threshold             = 5
      rds_cpu_high_threshold            = 95
      rds_connections_threshold         = 200
      elasticache_cpu_high_threshold    = 95
      elasticache_memory_high_threshold = 95
    }
    starter = {
      # More lenient thresholds for cost-sensitive environments
      alb_target_5xx_threshold          = 50
      alb_response_time_threshold       = 2.0
      alb_unhealthy_host_threshold      = 1
      ec2_cpu_high_threshold            = 90
      ec2_cpu_low_threshold             = 10
      rds_cpu_high_threshold            = 90
      rds_connections_threshold         = 100
      elasticache_cpu_high_threshold    = 90
      elasticache_memory_high_threshold = 90
    }
    standard = {
      # Balanced thresholds
      alb_target_5xx_threshold          = 20
      alb_response_time_threshold       = 1.0
      alb_unhealthy_host_threshold      = 1
      ec2_cpu_high_threshold            = 80
      ec2_cpu_low_threshold             = 20
      rds_cpu_high_threshold            = 80
      rds_connections_threshold         = 80
      elasticache_cpu_high_threshold    = 80
      elasticache_memory_high_threshold = 80
    }
    enterprise = {
      # Stricter thresholds for critical workloads
      alb_target_5xx_threshold          = 5
      alb_response_time_threshold       = 0.5
      alb_unhealthy_host_threshold      = 1
      ec2_cpu_high_threshold            = 70
      ec2_cpu_low_threshold             = 30
      rds_cpu_high_threshold            = 70
      rds_connections_threshold         = 70
      elasticache_cpu_high_threshold    = 70
      elasticache_memory_high_threshold = 70
    }
  }

  defaults = local.tier_defaults.standard

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Actions
  # ---------------------------------------------------------------------------
  default_alarm_actions             = var.alarm_actions
  default_ok_actions                = var.ok_actions
  default_insufficient_data_actions = var.insufficient_data_actions

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "cloudwatch-alarms"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
