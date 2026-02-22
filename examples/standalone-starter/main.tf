# =============================================================================
# Standalone Web App - Starter Tier
# =============================================================================
# Minimal setup for development. Uses the starter tier with no cache to keep
# costs low. Great for getting started quickly with a basic web application.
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
  default     = "dev"
}

# -----------------------------------------------------------------------------
# User Data - Install Nginx with health check endpoint
# -----------------------------------------------------------------------------
# Replace this with your own provisioning script in production.

locals {
  user_data = <<-EOF
    #!/bin/bash
    yum install -y nginx
    systemctl enable nginx
    systemctl start nginx

    # Health check endpoint
    echo "OK" > /usr/share/nginx/html/health

    # Info page (IMDSv2 requires token)
    TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
    INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
    LOCAL_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
    cat > /usr/share/nginx/html/index.html <<HTML
    <h1>${var.name} - ${var.environment}</h1>
    <p>Instance: $INSTANCE_ID</p>
    <p>IP: $LOCAL_IP</p>
    <p>Tier: starter</p>
    HTML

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

    # Add /stress location to default Nginx (port 80)
    cat > /etc/nginx/default.d/stress.conf << 'NGINXEOF'
    location /stress {
        proxy_pass http://127.0.0.1:8081;
        proxy_read_timeout 120s;
    }
    NGINXEOF
    systemctl reload nginx
  EOF
}

# -----------------------------------------------------------------------------
# Standalone Web App Blueprint
# -----------------------------------------------------------------------------

module "webapp" {
  source  = "app.terraform.io/canani/blueprint-standalone-web-app/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = "starter"

  # Bootstrap script — installs Nginx with a health check page
  user_data = local.user_data

  # Disable cache to save costs in dev
  create_cache = false

  # Optional: Override defaults
  # ami_id        = "ami-0123456789abcdef0"
  # instance_type = "t3.micro"
  # key_name      = "my-key"
  # alarm_email   = "ops@example.com"

  tags = {
    Example = "standalone-starter"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = module.webapp.vpc_id
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.webapp.alb_dns_name
}

output "http_url" {
  description = "HTTP URL"
  value       = module.webapp.http_url
}

output "database_endpoint" {
  description = "Database writer endpoint"
  value       = module.webapp.database_endpoint
}

output "database_secret_arn" {
  description = "Database credentials secret ARN"
  value       = module.webapp.database_secret_arn
}

output "config" {
  description = "Resolved configuration summary"
  value       = module.webapp.config
}
