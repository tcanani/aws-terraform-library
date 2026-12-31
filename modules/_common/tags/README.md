# Tags Module

Standardizes resource tags across all modules in the library, ensuring consistent metadata on every AWS resource.

## Features

- Default tags applied to all resources (Project, Environment, ManagedBy, Library, Tier)
- User-provided tags merged with defaults (user tags take precedence)
- Tags as list output for ASG propagation compatibility
- Tier label automatically set from tier variable or "custom" when null

## Usage

### Basic

```hcl
module "tags" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/_common/tags?ref=main"

  project_name = "myapp"
  environment  = "production"
  tier         = "standard"
}

# Use in resources
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags       = module.tags.tags
}
```

### With additional tags

```hcl
module "tags" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/_common/tags?ref=main"

  project_name = "myapp"
  environment  = "production"
  tier         = "enterprise"

  tags = {
    CostCenter = "engineering"
    Team       = "platform"
    Owner      = "devops@company.com"
  }
}

# Resulting tags:
# {
#   Project     = "myapp"
#   Environment = "production"
#   ManagedBy   = "terraform"
#   Library     = "aws-terraform-library"
#   Tier        = "enterprise"
#   CostCenter  = "engineering"
#   Team        = "platform"
#   Owner       = "devops@company.com"
# }
```

### Without tier (custom configuration)

```hcl
module "tags" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/_common/tags?ref=main"

  project_name = "myapp"
  environment  = "dev"
}

# Tier tag will be set to "custom"
```

### With ASG propagation

```hcl
module "tags" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/_common/tags?ref=main"

  project_name = "myapp"
  environment  = "production"
  tier         = "standard"
}

# Use tags_as_list for Auto Scaling Group tag propagation
resource "aws_autoscaling_group" "main" {
  # ...

  dynamic "tag" {
    for_each = module.tags.tags_as_list
    content {
      key                 = tag.value.key
      value               = tag.value.value
      propagate_at_launch = tag.value.propagate_at_launch
    }
  }
}
```

## Default Tags

Every resource tagged through this module receives the following tags automatically:

| Tag Key | Value | Description |
|---------|-------|-------------|
| Project | `var.project_name` | Project name identifier |
| Environment | `var.environment` | Deployment environment |
| ManagedBy | `terraform` | Infrastructure management tool |
| Library | `aws-terraform-library` | Source library identifier |
| Tier | `var.tier` or `custom` | Infrastructure tier level |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project_name | Name of the project (used in tags) | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| tier | Infrastructure tier (starter/standard/enterprise) | `string` | `null` | no |
| tags | Additional tags to merge with defaults | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| tags | Merged tags map to apply to resources |
| tags_as_list | Tags as list of objects with `propagate_at_launch` (for ASG usage) |
