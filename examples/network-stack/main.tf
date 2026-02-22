# =============================================================================
# Network Stack Example
# =============================================================================
# Complete infrastructure: VPC + NAT + Security Groups + ALB + ASG for a web app.
# =============================================================================

terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# -----------------------------------------------------------------------------
# Variables
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Project name"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "production"
}

variable "tier" {
  description = "Infrastructure tier"
  type        = string
  default     = "standard"
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS (optional)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# VPC
# -----------------------------------------------------------------------------

module "vpc" {
  source  = "app.terraform.io/canani/module-vpc/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  tags = {
    Stack = "network"
  }
}

# -----------------------------------------------------------------------------
# NAT Gateway
# -----------------------------------------------------------------------------

module "nat" {
  source  = "app.terraform.io/canani/module-nat/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id                  = module.vpc.id
  public_subnet_ids       = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.private_route_table_ids

  tags = {
    Stack = "network"
  }
}

# -----------------------------------------------------------------------------
# Security Groups
# -----------------------------------------------------------------------------

# ALB Security Group - Public facing
module "alb_sg" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier
  vpc_id      = module.vpc.id

  type = "alb"
  # allowed_cidr_blocks = ["0.0.0.0/0"]  # Default

  tags = {
    Stack = "network"
  }
}

# Web/App Security Group - Behind ALB
module "app_sg" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier
  vpc_id      = module.vpc.id

  type     = "app"
  app_port = 8080

  source_security_group_ids = [module.alb_sg.id]

  tags = {
    Stack = "network"
  }
}

# Database Security Group - Backend
module "db_sg" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier
  vpc_id      = module.vpc.id

  type            = "database"
  database_engine = "postgresql"

  source_security_group_ids = [module.app_sg.id]

  tags = {
    Stack = "network"
  }
}

# Cache Security Group - Backend
module "cache_sg" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier
  vpc_id      = module.vpc.id

  type = "cache"

  source_security_group_ids = [module.app_sg.id]

  tags = {
    Stack = "network"
  }
}

# -----------------------------------------------------------------------------
# Application Load Balancer
# -----------------------------------------------------------------------------

module "alb" {
  source  = "app.terraform.io/canani/module-alb/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.alb_sg.id]

  # Forward traffic to target group by default
  default_action_type      = "forward"
  default_target_group_arn = module.app_tg.arn

  # HTTPS requires certificate
  certificate_arn = var.certificate_arn
  enable_https    = var.certificate_arn != null

  # If no certificate, disable redirect
  http_to_https_redirect = var.certificate_arn != null

  tags = {
    Stack = "network"
  }
}

# -----------------------------------------------------------------------------
# Target Group
# -----------------------------------------------------------------------------

module "app_tg" {
  source  = "app.terraform.io/canani/module-target-group/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier
  vpc_id      = module.vpc.id

  port     = 8080
  protocol = "HTTP"

  health_check_path = "/health"

  tags = {
    Stack = "network"
  }
}

# -----------------------------------------------------------------------------
# Auto Scaling Group
# -----------------------------------------------------------------------------

module "asg" {
  source  = "app.terraform.io/canani/module-ec2-asg/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.app_sg.id]

  target_group_arns = [module.app_tg.arn]

  # Example user data — Nginx on port 8080 (matches app_port and TG port)
  user_data = <<-EOF
    #!/bin/bash
    yum install -y nginx
    sed -i 's/listen\s*80;/listen 8080;/' /etc/nginx/nginx.conf
    systemctl enable nginx
    systemctl start nginx
    echo "OK" > /usr/share/nginx/html/health
    TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
    INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
    echo "<h1>Hello from $INSTANCE_ID</h1>" > /usr/share/nginx/html/index.html

    # CPU stress endpoint — Python HTTP server that burns CPU via SHA256 hashing
    # Uses ForkingMixIn so each request forks a process → uses all CPU cores
    yum install -y python3
    cat > /opt/stress-server.py << 'PYEOF'
    #!/usr/bin/env python3
    import http.server, socketserver, hashlib, urllib.parse

    class StressHandler(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            params = urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query)
            iterations = int(params.get("n", ["50000"])[0])
            result = "seed"
            for i in range(iterations):
                result = hashlib.sha256(result.encode()).hexdigest()
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(f"OK - {iterations} hashes\n".encode())
        def log_message(self, format, *args):
            pass  # silence logs

    class ForkingStressServer(socketserver.ForkingMixIn, http.server.HTTPServer):
        max_children = 10

    ForkingStressServer(("127.0.0.1", 8081), StressHandler).serve_forever()
    PYEOF
    chmod +x /opt/stress-server.py
    nohup python3 /opt/stress-server.py &

    # Add /stress location to Nginx (port 8080)
    cat > /etc/nginx/default.d/stress.conf << 'NGINXEOF'
    location /stress {
        proxy_pass http://127.0.0.1:8081;
        proxy_read_timeout 120s;
    }
    NGINXEOF
    systemctl reload nginx
  EOF

  tags = {
    Stack = "compute"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "vpc" {
  description = "VPC outputs"
  value = {
    id                 = module.vpc.id
    cidr_block         = module.vpc.cidr_block
    azs                = module.vpc.azs
    public_subnet_ids  = module.vpc.public_subnet_ids
    private_subnet_ids = module.vpc.private_subnet_ids
    data_subnet_ids    = module.vpc.data_subnet_ids
  }
}

output "nat" {
  description = "NAT Gateway outputs"
  value = {
    ids        = module.nat.ids
    public_ips = module.nat.public_ips
    strategy   = module.nat.strategy
  }
}

output "security_groups" {
  description = "Security group IDs"
  value = {
    alb   = module.alb_sg.id
    app   = module.app_sg.id
    db    = module.db_sg.id
    cache = module.cache_sg.id
  }
}

output "tier_config" {
  description = "Tier configuration summary"
  value = {
    tier       = var.tier
    vpc_config = module.vpc.config
    nat_config = module.nat.config
  }
}

output "alb" {
  description = "ALB outputs"
  value = {
    id       = module.alb.id
    arn      = module.alb.arn
    dns_name = module.alb.dns_name
    config   = module.alb.config
  }
}

output "target_group" {
  description = "Target group outputs"
  value = {
    id     = module.app_tg.id
    arn    = module.app_tg.arn
    config = module.app_tg.config
  }
}

output "asg" {
  description = "Auto Scaling Group outputs"
  value = {
    id     = module.asg.id
    name   = module.asg.name
    config = module.asg.config
  }
}
