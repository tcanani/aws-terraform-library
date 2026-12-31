mock_provider "aws" {}

variables {
  name        = "app"
  environment = "dev"
  vpc_id      = "vpc-a"
}

run "bastion_is_closed_until_networks_are_named" {
  command = plan
  variables {
    type = "bastion"
  }
  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.this) == 0
    error_message = "SSH must not be open to the internet by default."
  }
}

run "bastion_accepts_the_named_networks" {
  command = plan
  variables {
    type                = "bastion"
    allowed_cidr_blocks = ["203.0.113.0/24", "198.51.100.0/24"]
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.this["0"].cidr_ipv4 == "203.0.113.0/24" && aws_vpc_security_group_ingress_rule.additional_cidrs["0-cidr-1"].cidr_ipv4 == "198.51.100.0/24"
    error_message = "Each network needs its own rule."
  }
}

run "alb_stays_public_by_default" {
  command = plan
  variables {
    type = "alb"
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.this["1"].cidr_ipv4 == "0.0.0.0/0"
    error_message = "A public load balancer is the default."
  }
}

run "ipv6_and_self_are_not_ignored" {
  command = apply
  variables {
    type = "custom"
    ingress_rules = [
      { from_port = 443, to_port = 443, protocol = "tcp", cidr_blocks = ["10.0.0.0/8"], ipv6_cidr_blocks = ["2001:db8::/32", "2001:db9::/32"] },
      { from_port = 0, to_port = 0, protocol = "-1", self = true },
    ]
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.additional_cidrs["0-cidr-1"].cidr_ipv6 == "2001:db8::/32" && aws_vpc_security_group_ingress_rule.additional_cidrs["0-cidr-2"].cidr_ipv6 == "2001:db9::/32"
    error_message = "Every IPv6 network needs its rule."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.this["1"].referenced_security_group_id == aws_security_group.this.id
    error_message = "self must refer to the group itself."
  }
}

run "rule_without_a_source_is_refused" {
  command = plan
  variables {
    type          = "custom"
    ingress_rules = [{ from_port = 22, to_port = 22, protocol = "tcp" }]
  }
  expect_failures = [var.ingress_rules]
}
