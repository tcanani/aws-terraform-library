# =============================================================================
# EKS Pod Identity Module - Locals
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix  = "${var.name}-${var.environment}"
  cluster_name = element(split("/", var.cluster_arn), 1)

  # IAM names are global and limited to 64 characters. The hash keeps the name
  # unique per cluster, namespace and ServiceAccount after it is shortened.
  role_label = "${local.name_prefix}-podid-${var.service_account_namespace}-${var.service_account_name}"
  role_hash  = substr(sha256("${var.cluster_arn}/${var.service_account_namespace}/${var.service_account_name}"), 0, 8)
  role_name  = "${trimsuffix(substr(local.role_label, 0, 55), "-")}-${local.role_hash}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "eks-pod-identity"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
