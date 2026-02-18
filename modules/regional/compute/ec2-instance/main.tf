# =============================================================================
# EC2 Instance Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role & Instance Profile
# -----------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? 1 : 0

  name = "${local.name_prefix}-ec2-role"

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
    Name = "${local.name_prefix}-ec2-role"
  })
}

# Attach SSM policy for Session Manager access
resource "aws_iam_role_policy_attachment" "ssm" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Attach CloudWatch agent policy
resource "aws_iam_role_policy_attachment" "cloudwatch" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# Attach custom policies
resource "aws_iam_role_policy_attachment" "custom" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? length(var.iam_role_policies) : 0

  role       = aws_iam_role.this[0].name
  policy_arn = var.iam_role_policies[count.index]
}

resource "aws_iam_instance_profile" "this" {
  count = var.create_iam_role && var.iam_instance_profile_arn == null ? 1 : 0

  name = "${local.name_prefix}-ec2-profile"
  role = aws_iam_role.this[0].name

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-ec2-profile"
  })
}

# -----------------------------------------------------------------------------
# EC2 Instance
# -----------------------------------------------------------------------------

resource "aws_instance" "this" {
  ami           = local.ami_id
  instance_type = local.instance_type
  subnet_id     = var.subnet_id
  key_name      = var.key_name
  user_data     = local.user_data
  monitoring    = local.enable_detailed_monitoring

  vpc_security_group_ids = var.security_group_ids

  iam_instance_profile = var.iam_instance_profile_arn != null ? var.iam_instance_profile_arn : (
    var.create_iam_role ? aws_iam_instance_profile.this[0].name : null
  )

  root_block_device {
    volume_size           = local.root_volume_size
    volume_type           = local.root_volume_type
    encrypted             = var.root_volume_encrypted
    kms_key_id            = var.root_volume_kms_key_id
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 required
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  tags = merge(local.tags, {
    Name = local.instance_name
  })

  volume_tags = merge(local.tags, {
    Name = "${local.name_prefix}-volume"
  })

  lifecycle {
    ignore_changes = [ami] # Allow AMI updates without recreation
  }
}

# -----------------------------------------------------------------------------
# Elastic IP
# -----------------------------------------------------------------------------

resource "aws_eip" "this" {
  count = local.associate_eip ? 1 : 0

  domain = "vpc"

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-eip"
  })
}

resource "aws_eip_association" "this" {
  count = local.associate_eip ? 1 : 0

  instance_id   = aws_instance.this.id
  allocation_id = aws_eip.this[0].id
}
