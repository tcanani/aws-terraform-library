# =============================================================================
# EKS Node Group Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM - Node Group Role
# -----------------------------------------------------------------------------

resource "aws_iam_role" "node" {
  name = "${local.name_prefix}-eks-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-eks-node-role"
  })
}

resource "aws_iam_role_policy_attachment" "worker_node_policy" {
  role       = aws_iam_role.node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "cni_policy" {
  role       = aws_iam_role.node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "ecr_read" {
  role       = aws_iam_role.node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# -----------------------------------------------------------------------------
# Launch Template
# -----------------------------------------------------------------------------

resource "aws_launch_template" "this" {
  name_prefix = "${local.name_prefix}-eks-"
  key_name    = var.ssh_key_name

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = local.disk_size
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
    }
  }

  dynamic "metadata_options" {
    for_each = var.require_imdsv2 ? [1] : []
    content {
      http_endpoint               = "enabled"
      http_tokens                 = "required"
      http_put_response_hop_limit = coalesce(var.imds_hop_limit, 1)
    }
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(local.tags, {
      Name = "${local.name_prefix}-eks-node"
    })
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-eks-lt"
  })
}

# -----------------------------------------------------------------------------
# SSH Access
# -----------------------------------------------------------------------------

# EKS does not accept remote_access together with a launch template. The key goes
# in the template, and SSH is opened in the cluster security group, which is the
# one the nodes use.

data "aws_eks_cluster" "this" {
  count = var.ssh_key_name != null && length(var.source_security_group_ids) > 0 ? 1 : 0

  name = var.cluster_name
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  count = var.ssh_key_name != null ? length(var.source_security_group_ids) : 0

  security_group_id            = data.aws_eks_cluster.this[0].vpc_config[0].cluster_security_group_id
  referenced_security_group_id = var.source_security_group_ids[count.index]
  description                  = "SSH to the nodes of ${local.node_group_name}"
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22

  tags = local.tags
}

# -----------------------------------------------------------------------------
# EKS Node Group
# -----------------------------------------------------------------------------

resource "aws_eks_node_group" "this" {
  cluster_name    = var.cluster_name
  node_group_name = local.node_group_name
  node_role_arn   = aws_iam_role.node.arn
  subnet_ids      = var.subnet_ids

  instance_types = local.instance_types
  capacity_type  = local.capacity_type
  ami_type       = local.ami_type
  labels         = var.kubernetes_labels

  launch_template {
    id      = aws_launch_template.this.id
    version = aws_launch_template.this.latest_version
  }

  scaling_config {
    desired_size = local.desired_size
    min_size     = local.min_size
    max_size     = local.max_size
  }

  update_config {
    max_unavailable = var.max_unavailable
  }

  dynamic "taint" {
    for_each = var.kubernetes_taints
    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  tags = merge(local.tags, {
    Name = local.node_group_name
  })

  depends_on = [
    aws_iam_role_policy_attachment.worker_node_policy,
    aws_iam_role_policy_attachment.cni_policy,
    aws_iam_role_policy_attachment.ecr_read,
  ]

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }
}
