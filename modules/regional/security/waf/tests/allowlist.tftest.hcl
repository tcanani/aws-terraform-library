mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      id     = "us-east-1"
      region = "us-east-1"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

variables {
  name        = "app"
  environment = "dev"
}

run "allowlist_rule_uses_an_action" {
  command = plan

  variables {
    ip_allowlist = ["203.0.113.0/24"]
  }

  assert {
    condition = alltrue([
      for r in aws_wafv2_web_acl.this.rule : length(r.override_action) == 0 && length(r.action) == 1 if r.name == "ip-allowlist"
    ])
    error_message = "override_action only applies to rule groups."
  }
}

run "one_common_rule_can_be_relaxed" {
  command = plan

  variables {
    tier                  = "standard"
    common_rules_to_count = ["SizeRestrictions_BODY"]
  }

  assert {
    condition = [
      for rule in aws_wafv2_web_acl.this.rule : one(rule.statement[0].managed_rule_group_statement[0].rule_action_override).name
      if try(rule.statement[0].managed_rule_group_statement[0].name, "") == "AWSManagedRulesCommonRuleSet"
    ] == ["SizeRestrictions_BODY"]
    error_message = "The rule must count, and the others keep blocking."
  }
}
