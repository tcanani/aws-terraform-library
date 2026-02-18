# EC2 Instance Module

Standalone EC2 instance with optional Elastic IP. Designed for the **basic** tier
where a single server in a public subnet replaces the ASG pattern.

## Usage

```hcl
module "instance" {
  source = "../../modules/regional/compute/ec2-instance"

  name        = "myapp"
  environment = "dev"
  tier        = "basic"

  subnet_id          = module.vpc.public_subnet_ids[0]
  security_group_ids = [module.app_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
  EOF
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Instance Type | t3.micro | t3.small | t3.medium | m5.large |
| Root Volume | 30GB gp3 | 30GB gp3 | 50GB gp3 | 100GB gp3 |
| Elastic IP | Yes | No | No | No |
| Monitoring | Basic | Basic | Detailed | Detailed |
