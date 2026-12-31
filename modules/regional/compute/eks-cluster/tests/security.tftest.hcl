mock_provider "aws" {
  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }

  mock_resource "aws_eks_cluster" {
    defaults = {
      certificate_authority = [{ data = "bW9jaw==" }]
    }
  }

  mock_resource "aws_kms_key" {
    defaults = {
      arn = "arn:aws:kms:us-east-1:123456789012:key/mock"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

mock_provider "tls" {}

variables {
  public_access_cidrs = ["198.51.100.0/24"]
  name                = "app"
  environment         = "dev"
  tier                = "standard"
  subnet_ids          = ["subnet-a", "subnet-b"]
}

run "defaults_leave_new_settings_unset" {
  command = plan

  assert {
    condition     = output.config.support_type == null && output.config.authentication_mode == null
    error_message = "New settings must stay unset unless the caller asks for them."
  }

  assert {
    condition     = length(aws_eks_access_entry.this) == 0 && length(aws_eks_access_policy_association.this) == 0
    error_message = "No access entry may be created by default."
  }
}

run "support_type_reaches_the_cluster" {
  command = plan

  variables {
    support_type = "STANDARD"
  }

  assert {
    condition     = aws_eks_cluster.this[0].upgrade_policy[0].support_type == "STANDARD"
    error_message = "support_type must reach the cluster upgrade policy."
  }
}

run "unknown_support_type_is_rejected" {
  command = plan

  variables {
    support_type = "FOREVER"
  }

  expect_failures = [var.support_type]
}

run "authentication_mode_reaches_the_cluster" {
  command = plan

  variables {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = false
  }

  assert {
    condition     = aws_eks_cluster.this[0].access_config[0].authentication_mode == "API"
    error_message = "authentication_mode must reach the cluster access config."
  }

  assert {
    condition     = aws_eks_cluster.this[0].access_config[0].bootstrap_cluster_creator_admin_permissions == false
    error_message = "The cluster creator must not become admin when the caller turns it off."
  }
}

run "unknown_authentication_mode_is_rejected" {
  command = plan

  variables {
    authentication_mode = "NONE"
  }

  expect_failures = [var.authentication_mode]
}

run "bootstrap_setting_without_authentication_mode_is_rejected" {
  command = plan

  variables {
    bootstrap_cluster_creator_admin_permissions = false
  }

  expect_failures = [var.bootstrap_cluster_creator_admin_permissions]
}

run "access_policy_is_limited_to_namespaces" {
  command = plan

  variables {
    authentication_mode = "API"
    access_entries = {
      viewer = {
        principal_arn = "arn:aws:iam::123456789012:role/viewer"
        policy_associations = {
          view = {
            policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"
            namespaces = ["agents"]
          }
        }
      }
    }
  }

  assert {
    condition     = aws_eks_access_entry.this["viewer"].principal_arn == "arn:aws:iam::123456789012:role/viewer"
    error_message = "The access entry must use the given principal."
  }

  assert {
    condition     = aws_eks_access_policy_association.this["viewer/view"].access_scope[0].type == "namespace"
    error_message = "Naming namespaces must limit the policy to them."
  }

  assert {
    condition     = toset(aws_eks_access_policy_association.this["viewer/view"].access_scope[0].namespaces) == toset(["agents"])
    error_message = "The policy must cover only the given namespaces."
  }
}

run "cluster_wide_access_must_be_explicit" {
  command = plan

  variables {
    authentication_mode = "API"
    access_entries = {
      admin = {
        principal_arn = "arn:aws:iam::123456789012:role/admin"
        policy_associations = {
          admin = { policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy" }
        }
      }
    }
  }

  expect_failures = [var.access_entries]
}

run "access_entries_without_api_mode_are_rejected" {
  command = plan

  variables {
    access_entries = {
      viewer = { principal_arn = "arn:aws:iam::123456789012:role/viewer" }
    }
  }

  expect_failures = [var.access_entries]
}

run "same_policy_twice_for_one_principal_is_rejected" {
  command = plan

  variables {
    authentication_mode = "API"
    access_entries = {
      dev = {
        principal_arn = "arn:aws:iam::123456789012:role/dev"
        policy_associations = {
          a = { policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy", namespaces = ["a"] }
          b = { policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy", namespaces = ["b"] }
        }
      }
    }
  }

  expect_failures = [var.access_entries]
}

run "same_principal_twice_is_rejected" {
  command = plan

  variables {
    authentication_mode = "API"
    access_entries = {
      a = { principal_arn = "arn:aws:iam::123456789012:role/dev" }
      b = { principal_arn = "arn:aws:iam::123456789012:role/dev" }
    }
  }

  expect_failures = [var.access_entries]
}

run "node_entry_with_policy_is_rejected" {
  command = plan

  variables {
    authentication_mode = "API"
    access_entries = {
      nodes = {
        principal_arn = "arn:aws:iam::123456789012:role/nodes"
        type          = "EC2_LINUX"
        policy_associations = {
          admin = { policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy", cluster_wide = true }
        }
      }
    }
  }

  expect_failures = [var.access_entries]
}

run "reserved_group_is_rejected" {
  command = plan

  variables {
    authentication_mode = "API"
    access_entries = {
      dev = {
        principal_arn     = "arn:aws:iam::123456789012:role/dev"
        kubernetes_groups = ["system:masters"]
      }
    }
  }

  expect_failures = [var.access_entries]
}

run "defaults_send_no_new_setting_to_aws" {
  command = apply

  variables {
    enable_oidc = false
  }

  assert {
    condition     = length(aws_eks_cluster.this[0].upgrade_policy) == 0 && length(aws_eks_cluster.this[0].access_config) == 0
    error_message = "Existing clusters must not receive an upgrade policy or an access config."
  }
}

run "public_endpoint_needs_named_networks" {
  command = plan

  variables {
    public_access_cidrs = null
  }

  expect_failures = [aws_eks_cluster.this]
}
