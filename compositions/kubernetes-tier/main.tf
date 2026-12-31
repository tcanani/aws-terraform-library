# =============================================================================
# Kubernetes Tier Composition - Main
# =============================================================================
# Combines: EKS Cluster, Node Group, Fargate Profile, IRSA, Addons, VPC Endpoints
# =============================================================================

# -----------------------------------------------------------------------------
# EKS Cluster
# -----------------------------------------------------------------------------

module "eks_cluster" {
  source  = "app.terraform.io/canani/module-eks-cluster/aws"
  version = "~> 1.0"
  count  = local.enabled ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  kubernetes_version = var.kubernetes_version
  subnet_ids         = var.subnet_ids
  security_group_ids = var.security_group_ids

  endpoint_public_access  = var.endpoint_public_access
  endpoint_private_access = var.endpoint_private_access
  public_access_cidrs     = var.public_access_cidrs

  support_type                                = var.support_type
  authentication_mode                         = var.authentication_mode
  bootstrap_cluster_creator_admin_permissions = var.bootstrap_cluster_creator_admin_permissions
  access_entries                              = var.access_entries

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Node Group
# -----------------------------------------------------------------------------

module "node_group" {
  source  = "app.terraform.io/canani/module-eks-node-group/aws"
  version = "~> 1.0"
  count  = local.enabled && local.node_group_count > 0 ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  cluster_name = module.eks_cluster[0].name
  subnet_ids   = var.subnet_ids

  require_imdsv2 = var.require_imdsv2
  imds_hop_limit = var.imds_hop_limit

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Fargate Profile
# -----------------------------------------------------------------------------

module "fargate_profile" {
  source  = "app.terraform.io/canani/module-eks-fargate-profile/aws"
  version = "~> 1.0"
  count  = local.enabled && local.enable_fargate ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  cluster_name = module.eks_cluster[0].name
  subnet_ids   = var.subnet_ids
  selectors    = var.fargate_selectors

  tags = local.tags
}

# -----------------------------------------------------------------------------
# IRSA for EBS CSI Driver
# -----------------------------------------------------------------------------

module "ebs_csi_irsa" {
  source  = "app.terraform.io/canani/module-irsa/aws"
  version = "~> 1.0"
  count  = local.create_ebs_csi_role ? 1 : 0

  name        = "${var.name}-ebs-csi"
  environment = var.environment
  tier        = var.tier

  oidc_provider_arn = module.eks_cluster[0].oidc_provider_arn
  oidc_provider_url = module.eks_cluster[0].oidc_provider_url

  service_account_name      = "ebs-csi-controller-sa"
  service_account_namespace = "kube-system"

  managed_policy_arns = ["arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"]

  tags = local.tags
}

# -----------------------------------------------------------------------------
# EKS Addons
# -----------------------------------------------------------------------------

module "addons" {
  source  = "app.terraform.io/canani/module-eks-addons/aws"
  version = "~> 1.0"
  count  = local.enabled && local.enable_addons ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  cluster_name = module.eks_cluster[0].name
  addons       = local.addons

  service_account_role_arns = local.addon_role_arns

  enable_network_policy     = var.enable_network_policy
  enable_pod_identity_agent = var.enable_pod_identity_agent

  # The driver must not start before its role has permissions.
  depends_on = [module.ebs_csi_irsa]

  tags = local.tags
}

# -----------------------------------------------------------------------------
# VPC Endpoints
# -----------------------------------------------------------------------------

module "vpc_endpoints" {
  source  = "app.terraform.io/canani/module-vpc-endpoints/aws"
  version = "~> 1.0"
  count  = local.enabled && local.enable_vpc_endpoints ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id     = var.vpc_id
  subnet_ids = local.endpoint_subnet_ids

  interface_endpoints = concat(
    ["ecr.api", "ecr.dkr", "logs", "sts"],
    var.enable_pod_identity_agent ? ["eks-auth"] : []
  )

  gateway_endpoints = ["s3"]
  route_table_ids   = var.route_table_ids

  tags = local.tags
}
