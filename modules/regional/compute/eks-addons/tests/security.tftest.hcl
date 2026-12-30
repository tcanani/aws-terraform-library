mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

variables {
  name         = "app"
  environment  = "dev"
  tier         = "standard"
  cluster_name = "app-dev-eks"
}

run "defaults_leave_addons_untouched" {
  command = apply

  assert {
    condition     = !strcontains(aws_eks_addon.this["vpc-cni"].configuration_values, "enableNetworkPolicy")
    error_message = "Network policy enforcement must stay off by default."
  }

  assert {
    condition     = !contains(keys(aws_eks_addon.this), "eks-pod-identity-agent")
    error_message = "The Pod Identity agent must not appear by default."
  }
}

run "network_policy_is_enforced_when_enabled" {
  command = plan

  variables {
    enable_network_policy = true
  }

  assert {
    condition     = jsondecode(aws_eks_addon.this["vpc-cni"].configuration_values).enableNetworkPolicy == "true"
    error_message = "The VPC CNI must enforce network policies."
  }
}

run "network_policy_keeps_caller_configuration" {
  command = plan

  variables {
    enable_network_policy = true
    addons = {
      vpc-cni = { configuration_values = "{\"env\":{\"WARM_IP_TARGET\":\"5\"}}" }
    }
  }

  assert {
    condition     = jsondecode(aws_eks_addon.this["vpc-cni"].configuration_values).env.WARM_IP_TARGET == "5"
    error_message = "Enabling network policies must not drop the caller's settings."
  }

  assert {
    condition     = jsondecode(aws_eks_addon.this["vpc-cni"].configuration_values).enableNetworkPolicy == "true"
    error_message = "The caller's settings must not switch enforcement off."
  }
}

run "network_policy_without_vpc_cni_is_rejected" {
  command = plan

  variables {
    enable_network_policy = true
    addons                = { coredns = {} }
  }

  expect_failures = [var.enable_network_policy]
}

run "pod_identity_agent_joins_the_tier_addons" {
  command = plan

  variables {
    enable_pod_identity_agent = true
  }

  assert {
    condition     = contains(keys(aws_eks_addon.this), "eks-pod-identity-agent")
    error_message = "The Pod Identity agent must be installed."
  }

  assert {
    condition     = contains(keys(aws_eks_addon.this), "vpc-cni")
    error_message = "The tier addons must stay installed."
  }
}

run "caller_version_of_the_agent_is_kept" {
  command = plan

  variables {
    enable_pod_identity_agent = true
    addons = {
      vpc-cni                = {}
      eks-pod-identity-agent = { addon_version = "v1.3.4-eksbuild.1" }
    }
  }

  assert {
    condition     = aws_eks_addon.this["eks-pod-identity-agent"].addon_version == "v1.3.4-eksbuild.1"
    error_message = "Turning the agent on must not replace the version the caller pinned."
  }
}

run "addon_role_reaches_a_tier_addon" {
  command = plan

  variables {
    service_account_role_arns = {
      aws-ebs-csi-driver = "arn:aws:iam::123456789012:role/ebs"
    }
  }

  assert {
    condition     = aws_eks_addon.this["aws-ebs-csi-driver"].service_account_role_arn == "arn:aws:iam::123456789012:role/ebs"
    error_message = "The role must reach the addon that the tier installs."
  }
}

run "role_set_on_the_addon_wins" {
  command = plan

  variables {
    addons = {
      aws-ebs-csi-driver = { service_account_role_arn = "arn:aws:iam::123456789012:role/own" }
    }
    service_account_role_arns = {
      aws-ebs-csi-driver = "arn:aws:iam::123456789012:role/ebs"
    }
  }

  assert {
    condition     = aws_eks_addon.this["aws-ebs-csi-driver"].service_account_role_arn == "arn:aws:iam::123456789012:role/own"
    error_message = "A role the caller set on the addon must be kept."
  }
}
