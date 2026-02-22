# =============================================================================
# Standalone Web App - Standard Tier (Production)
# =============================================================================
# Production-ready setup with Multi-AZ, HTTPS, backup, and alarm notifications.
# Suitable for production workloads that need high availability.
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

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
}

variable "alarm_email" {
  description = "Email for alarm notifications (optional)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# User Data - Install Nginx with health check endpoint
# -----------------------------------------------------------------------------
# Replace this with your own provisioning script in production.

locals {
  user_data = <<-EOF
    #!/bin/bash
    yum install -y nginx python3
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
    <p>Tier: standard</p>
    HTML

    # CPU stress endpoint — Python HTTP server that burns CPU via SHA256 hashing
    # Uses ForkingMixIn so each request forks a process → uses all CPU cores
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

    # Add /stress location to default Nginx (port 80) via config snippet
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
  tier        = "standard"

  # Bootstrap script — installs Nginx with a health check page
  user_data = local.user_data

  # HTTPS
  certificate_arn = var.certificate_arn

  # Database
  database_name = "production_app"

  # Observability and alarms
  create_observability   = true
  create_alarm_sns_topic = true
  alarm_email            = var.alarm_email

  # Backup
  enable_backup = true

  # Optional: Customize further
  # health_check_path = "/api/health"
  # target_port       = 8080
  # min_size          = 2
  # max_size          = 6
  # kms_key_arn       = "arn:aws:kms:us-east-1:123456789012:key/..."

  tags = {
    Example = "standalone-standard"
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

output "https_url" {
  description = "HTTPS URL"
  value       = module.webapp.https_url
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.webapp.asg_name
}

output "database_endpoint" {
  description = "Database writer endpoint"
  value       = module.webapp.database_endpoint
}

output "database_reader_endpoint" {
  description = "Database reader endpoint"
  value       = module.webapp.database_reader_endpoint
}

output "database_secret_arn" {
  description = "Database credentials secret ARN"
  value       = module.webapp.database_secret_arn
}

output "cache_endpoint" {
  description = "Cache primary endpoint"
  value       = module.webapp.cache_endpoint
}

output "backup_vault_arn" {
  description = "Backup vault ARN"
  value       = module.webapp.backup_vault_arn
}

output "alarm_sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  value       = module.webapp.alarm_sns_topic_arn
}

output "config" {
  description = "Resolved configuration summary"
  value       = module.webapp.config
}
