mock_provider "aws" {}

variables {
  name                      = "app"
  environment               = "dev"
  cluster_arn               = "arn:aws:eks:us-east-1:123456789012:cluster/app-dev-eks"
  service_account_namespace = "agents"
  service_account_name      = "fixer"
}

run "association_binds_one_service_account" {
  command = plan

  assert {
    condition     = aws_eks_pod_identity_association.this.cluster_name == "app-dev-eks"
    error_message = "The association must target the cluster in cluster_arn."
  }

  assert {
    condition     = aws_eks_pod_identity_association.this.namespace == "agents" && aws_eks_pod_identity_association.this.service_account == "fixer"
    error_message = "The association must target only the given ServiceAccount."
  }
}

run "role_trusts_only_the_eks_pod_identity_service" {
  command = plan

  assert {
    condition     = jsondecode(aws_iam_role.this.assume_role_policy).Statement[0].Principal == { Service = "pods.eks.amazonaws.com" }
    error_message = "Only the EKS Pod Identity service may assume the role."
  }

  assert {
    condition     = toset(jsondecode(aws_iam_role.this.assume_role_policy).Statement[0].Action) == toset(["sts:AssumeRole", "sts:TagSession"])
    error_message = "Pod Identity needs AssumeRole and TagSession, and nothing else."
  }
}

run "role_cannot_be_reused_by_another_workload" {
  command = plan

  assert {
    condition = jsondecode(aws_iam_role.this.assume_role_policy).Statement[0].Condition == {
      StringEquals = {
        "aws:RequestTag/eks-cluster-arn"            = "arn:aws:eks:us-east-1:123456789012:cluster/app-dev-eks"
        "aws:RequestTag/kubernetes-namespace"       = "agents"
        "aws:RequestTag/kubernetes-service-account" = "fixer"
      }
    }
    error_message = "The trust policy must name the cluster, the namespace and the ServiceAccount."
  }
}

run "role_starts_without_permissions" {
  command = plan

  assert {
    condition     = length(aws_iam_role_policy_attachment.this) == 0 && length(aws_iam_role_policy.this) == 0
    error_message = "Permissions must come only from the caller."
  }
}

run "wildcard_service_account_is_rejected" {
  command = plan

  variables {
    service_account_name = "*"
  }

  expect_failures = [var.service_account_name]
}

run "wildcard_namespace_is_rejected" {
  command = plan

  variables {
    service_account_namespace = "*"
  }

  expect_failures = [var.service_account_namespace]
}

run "cluster_name_instead_of_arn_is_rejected" {
  command = plan

  variables {
    cluster_arn = "app-dev-eks"
  }

  expect_failures = [var.cluster_arn]
}

run "long_names_fit_the_iam_limit" {
  command = plan

  variables {
    name                      = "mycompany"
    environment               = "production"
    service_account_namespace = "kube-system"
    service_account_name      = "aws-load-balancer-controller"
  }

  assert {
    condition     = length(aws_iam_role.this.name) <= 64
    error_message = "IAM role names are limited to 64 characters."
  }
}

run "name_of_one_workload" {
  command = plan

  variables {
    service_account_namespace = "a-b"
    service_account_name      = "c"
  }
}

run "name_differs_for_a_similar_workload" {
  command = plan

  variables {
    service_account_namespace = "a"
    service_account_name      = "b-c"
  }

  assert {
    condition     = aws_iam_role.this.name != run.name_of_one_workload.config.role_name
    error_message = "Two workloads must never share a role name."
  }
}

run "name_differs_for_another_cluster" {
  command = plan

  variables {
    cluster_arn               = "arn:aws:eks:eu-west-1:123456789012:cluster/app-dev-eks"
    service_account_namespace = "a-b"
    service_account_name      = "c"
  }

  assert {
    condition     = aws_iam_role.this.name != run.name_of_one_workload.config.role_name
    error_message = "IAM is global, so the same workload in another region needs another role name."
  }
}

run "policy_created_in_the_same_apply_can_be_attached" {
  command = plan

  module {
    source = "./tests/new-policy"
  }
}
