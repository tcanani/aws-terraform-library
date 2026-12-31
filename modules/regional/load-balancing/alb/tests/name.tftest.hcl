mock_provider "aws" {}

variables {
  name               = "customer-portal-app1"
  environment        = "production"
  vpc_id             = "vpc-12345678"
  subnet_ids         = ["subnet-11111111", "subnet-22222222"]
  security_group_ids = ["sg-12345678"]
}

run "long_names_stay_valid_and_different" {
  command = plan

  assert {
    condition     = length(aws_lb.this.name) <= 32 && can(regex("[a-z0-9]$", aws_lb.this.name)) && aws_lb.this.name != "customer-portal-app1-production-a"
    error_message = "The name must fit in 32 characters, not end with a hyphen and carry the hash."
  }
}

run "short_names_do_not_change" {
  command = plan

  variables {
    name = "app"
  }

  assert {
    condition     = aws_lb.this.name == "app-production-alb"
    error_message = "A name that fits must be used as it is."
  }
}
