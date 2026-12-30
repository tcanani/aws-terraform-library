mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }

  mock_data "aws_vpc" {
    defaults = {
      cidr_block = "10.0.0.0/16"
    }
  }
}

mock_provider "tls" {}

variables {
  name        = "app"
  environment = "dev"
  tier        = "standard"
  vpc_id      = "vpc-a"
  subnet_ids  = ["subnet-a", "subnet-b"]
}

run "defaults_match_the_previous_release" {
  command = plan

  assert {
    condition     = output.config.cluster.support_type == null && output.config.cluster.authentication_mode == null && length(output.config.cluster.access_entries) == 0
    error_message = "The cluster must not change unless the caller asks for it."
  }

  assert {
    condition     = output.config.cluster.endpoint_public_access && output.config.cluster.endpoint_private_access && output.config.cluster.public_access_cidrs == tolist(["0.0.0.0/0"])
    error_message = "The API endpoint must keep the tier defaults."
  }

  assert {
    condition     = !output.config.require_imdsv2 && !output.config.enable_network_policy && !output.config.enable_pod_identity_agent
    error_message = "Node and addon controls must stay off."
  }

  assert {
    condition     = !contains(output.config.interface_endpoints, "eks-auth")
    error_message = "No extra VPC endpoint may be created."
  }
}

run "api_endpoint_can_be_private" {
  command = plan

  variables {
    endpoint_public_access  = false
    endpoint_private_access = true
  }

  assert {
    condition     = !output.config.cluster.endpoint_public_access && output.config.cluster.endpoint_private_access
    error_message = "The caller must be able to close the public endpoint."
  }
}

run "api_endpoint_can_be_limited_to_networks" {
  command = plan

  variables {
    public_access_cidrs = ["203.0.113.0/24"]
  }

  assert {
    condition     = output.config.cluster.public_access_cidrs == tolist(["203.0.113.0/24"])
    error_message = "The caller must be able to limit who reaches the public endpoint."
  }
}

run "cluster_controls_reach_the_cluster" {
  command = plan

  variables {
    support_type        = "STANDARD"
    authentication_mode = "API"
    access_entries = {
      viewer = { principal_arn = "arn:aws:iam::123456789012:role/viewer" }
    }
    bootstrap_cluster_creator_admin_permissions = false
  }

  assert {
    condition     = output.config.cluster.bootstrap_cluster_creator_admin_permissions == false
    error_message = "Turning off the creator's admin access must reach the cluster module."
  }

  assert {
    condition     = output.config.cluster.support_type == "STANDARD" && output.config.cluster.authentication_mode == "API" && output.config.cluster.access_entries == tolist(["viewer"])
    error_message = "Cluster controls must reach the cluster module."
  }
}

run "node_and_addon_controls_reach_their_modules" {
  command = plan

  variables {
    require_imdsv2            = true
    imds_hop_limit            = 2
    enable_network_policy     = true
    enable_pod_identity_agent = true
  }

  assert {
    condition     = output.config.require_imdsv2 && output.config.imds_hop_limit == 2 && output.config.enable_network_policy && output.config.enable_pod_identity_agent
    error_message = "Node and addon controls must reach their modules."
  }

  assert {
    condition     = contains(output.config.interface_endpoints, "eks-auth")
    error_message = "Without the eks-auth endpoint, private nodes cannot get Pod Identity credentials."
  }
}

run "network_policy_without_addons_is_rejected" {
  command = plan

  variables {
    enable_addons         = false
    enable_network_policy = true
  }

  expect_failures = [var.enable_network_policy]
}

run "pod_identity_without_addons_is_rejected" {
  command = plan

  variables {
    enable_addons             = false
    enable_pod_identity_agent = true
  }

  expect_failures = [var.enable_pod_identity_agent]
}

run "private_endpoint_can_be_added_to_a_public_tier" {
  command = plan

  variables {
    tier                    = "starter"
    endpoint_private_access = true
    public_access_cidrs     = ["203.0.113.0/24"]
  }

  assert {
    condition     = output.config.cluster.endpoint_private_access
    error_message = "endpoint_private_access must reach the cluster module."
  }
}

run "limited_public_endpoint_that_cuts_off_the_nodes_is_rejected" {
  command = plan

  variables {
    tier                = "starter"
    public_access_cidrs = ["203.0.113.0/24"]
  }

  expect_failures = [output.cluster_endpoint]
}

run "cluster_without_any_endpoint_is_rejected" {
  command = plan

  variables {
    endpoint_public_access  = false
    endpoint_private_access = false
  }

  expect_failures = [output.cluster_endpoint]
}

run "empty_network_list_is_rejected" {
  command = plan

  variables {
    public_access_cidrs = []
  }

  expect_failures = [var.public_access_cidrs]
}
