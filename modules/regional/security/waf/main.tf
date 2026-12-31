# =============================================================================
# WAF Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IP Sets
# -----------------------------------------------------------------------------

resource "aws_wafv2_ip_set" "allowlist" {
  count = local.has_ip_allowlist ? 1 : 0

  name               = "${local.name_prefix}-allowlist"
  description        = "IP allowlist for ${var.name}"
  scope              = var.scope
  ip_address_version = "IPV4"
  addresses          = var.ip_allowlist

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-allowlist"
  })
}

resource "aws_wafv2_ip_set" "blocklist" {
  count = local.has_ip_blocklist ? 1 : 0

  name               = "${local.name_prefix}-blocklist"
  description        = "IP blocklist for ${var.name}"
  scope              = var.scope
  ip_address_version = "IPV4"
  addresses          = var.ip_blocklist

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-blocklist"
  })
}

# -----------------------------------------------------------------------------
# Web ACL
# -----------------------------------------------------------------------------

resource "aws_wafv2_web_acl" "this" {
  name        = local.web_acl_name
  description = var.description != null ? var.description : "WAF for ${var.name} - ${var.environment}"
  scope       = var.scope

  default_action {
    dynamic "allow" {
      for_each = var.default_action == "allow" ? [1] : []
      content {}
    }
    dynamic "block" {
      for_each = var.default_action == "block" ? [1] : []
      content {}
    }
  }

  # ---------------------------------------------------------------------------
  # IP Allowlist (Priority 1)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = local.has_ip_allowlist ? [1] : []
    content {
      name     = "ip-allowlist"
      priority = 1

      statement {
        ip_set_reference_statement {
          arn = aws_wafv2_ip_set.allowlist[0].arn
        }
      }

      action {
        allow {}
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-ip-allowlist"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # IP Blocklist (Priority 2)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = local.has_ip_blocklist ? [1] : []
    content {
      name     = "ip-blocklist"
      priority = 2

      statement {
        ip_set_reference_statement {
          arn = aws_wafv2_ip_set.blocklist[0].arn
        }
      }

      action {
        block {}
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-ip-blocklist"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Geo Blocklist (Priority 3)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = local.has_geo_blocklist ? [1] : []
    content {
      name     = "geo-blocklist"
      priority = 3

      statement {
        geo_match_statement {
          country_codes = var.geo_blocklist
        }
      }

      action {
        block {}
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-geo-blocklist"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Geo Allowlist (Priority 4)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = local.has_geo_allowlist ? [1] : []
    content {
      name     = "geo-allowlist"
      priority = 4

      statement {
        not_statement {
          statement {
            geo_match_statement {
              country_codes = var.geo_allowlist
            }
          }
        }
      }

      action {
        block {}
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-geo-allowlist"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Rate Limiting (Priority 10)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = local.enable_rate_limiting ? [1] : []
    content {
      name     = "rate-limit"
      priority = 10

      statement {
        rate_based_statement {
          limit              = local.rate_limit
          aggregate_key_type = "IP"
        }
      }

      action {
        dynamic "block" {
          for_each = var.rate_limit_action == "block" ? [1] : []
          content {}
        }
        dynamic "count" {
          for_each = var.rate_limit_action == "count" ? [1] : []
          content {}
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-rate-limit"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # AWS Managed Rules - Common Rule Set (Priority 20)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = local.enable_common_rules ? [1] : []
    content {
      name     = "aws-common-rules"
      priority = 20

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = "AWSManagedRulesCommonRuleSet"
          vendor_name = "AWS"

          dynamic "rule_action_override" {
            for_each = var.common_rules_to_count
            content {
              name = rule_action_override.value
              action_to_use {
                count {}
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-aws-common"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # AWS Managed Rules - Known Bad Inputs (Priority 21)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = local.enable_known_bad_inputs ? [1] : []
    content {
      name     = "aws-known-bad-inputs"
      priority = 21

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = "AWSManagedRulesKnownBadInputsRuleSet"
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-aws-bad-inputs"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # AWS Managed Rules - SQL Injection (Priority 22)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = local.enable_sql_injection ? [1] : []
    content {
      name     = "aws-sql-injection"
      priority = 22

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = "AWSManagedRulesSQLiRuleSet"
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-aws-sqli"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # AWS Managed Rules - Linux (Priority 23)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = var.enable_linux_rules ? [1] : []
    content {
      name     = "aws-linux-rules"
      priority = 23

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = "AWSManagedRulesLinuxRuleSet"
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-aws-linux"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # AWS Managed Rules - PHP (Priority 24)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = var.enable_php_rules ? [1] : []
    content {
      name     = "aws-php-rules"
      priority = 24

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = "AWSManagedRulesPHPRuleSet"
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-aws-php"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # AWS Managed Rules - WordPress (Priority 25)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = var.enable_wordpress_rules ? [1] : []
    content {
      name     = "aws-wordpress-rules"
      priority = 25

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = "AWSManagedRulesWordPressRuleSet"
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-aws-wordpress"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # AWS Managed Rules - Bot Control (Priority 30)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = local.enable_bot_control ? [1] : []
    content {
      name     = "aws-bot-control"
      priority = 30

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = "AWSManagedRulesBotControlRuleSet"
          vendor_name = "AWS"

          managed_rule_group_configs {
            aws_managed_rules_bot_control_rule_set {
              inspection_level = var.bot_control_inspection_level
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-aws-bot-control"
        sampled_requests_enabled   = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Custom Rules (Priority 100+)
  # ---------------------------------------------------------------------------
  dynamic "rule" {
    for_each = var.custom_rules
    content {
      name     = rule.value.name
      priority = rule.value.priority + 100

      action {
        dynamic "allow" {
          for_each = rule.value.action == "allow" ? [1] : []
          content {}
        }
        dynamic "block" {
          for_each = rule.value.action == "block" ? [1] : []
          content {}
        }
        dynamic "count" {
          for_each = rule.value.action == "count" ? [1] : []
          content {}
        }
      }

      dynamic "statement" {
        for_each = rule.value.byte_match_statement != null ? [rule.value.byte_match_statement] : []
        content {
          byte_match_statement {
            positional_constraint = statement.value.positional_constraint
            search_string         = statement.value.search_string

            dynamic "field_to_match" {
              for_each = [statement.value.field_to_match]
              content {
                dynamic "body" {
                  for_each = field_to_match.value.type == "body" ? [1] : []
                  content {}
                }
                dynamic "method" {
                  for_each = field_to_match.value.type == "method" ? [1] : []
                  content {}
                }
                dynamic "query_string" {
                  for_each = field_to_match.value.type == "query_string" ? [1] : []
                  content {}
                }
                dynamic "uri_path" {
                  for_each = field_to_match.value.type == "uri_path" ? [1] : []
                  content {}
                }
                dynamic "single_header" {
                  for_each = field_to_match.value.type == "single_header" ? [1] : []
                  content {
                    name = field_to_match.value.name
                  }
                }
              }
            }

            dynamic "text_transformation" {
              for_each = statement.value.text_transformations
              content {
                priority = text_transformation.value.priority
                type     = text_transformation.value.type
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${local.name_prefix}-${rule.value.name}"
        sampled_requests_enabled   = true
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = local.web_acl_name
    sampled_requests_enabled   = true
  }

  tags = merge(local.tags, {
    Name = local.web_acl_name
  })
}

# -----------------------------------------------------------------------------
# Web ACL Association
# -----------------------------------------------------------------------------

resource "aws_wafv2_web_acl_association" "this" {
  for_each = toset(var.resource_arns)

  resource_arn = each.value
  web_acl_arn  = aws_wafv2_web_acl.this.arn
}

# -----------------------------------------------------------------------------
# Logging Configuration
# -----------------------------------------------------------------------------

resource "aws_wafv2_web_acl_logging_configuration" "this" {
  count = local.logging_enabled ? 1 : 0

  log_destination_configs = var.log_destination_arns
  resource_arn            = aws_wafv2_web_acl.this.arn

  dynamic "logging_filter" {
    for_each = length(var.logging_filter.filters) > 0 ? [var.logging_filter] : []
    content {
      default_behavior = logging_filter.value.default_behavior

      dynamic "filter" {
        for_each = logging_filter.value.filters
        content {
          behavior    = filter.value.behavior
          requirement = filter.value.requirement

          dynamic "condition" {
            for_each = filter.value.conditions
            content {
              dynamic "action_condition" {
                for_each = condition.value.action_condition != null ? [condition.value.action_condition] : []
                content {
                  action = action_condition.value.action
                }
              }
              dynamic "label_name_condition" {
                for_each = condition.value.label_name_condition != null ? [condition.value.label_name_condition] : []
                content {
                  label_name = label_name_condition.value.label_name
                }
              }
            }
          }
        }
      }
    }
  }
}
