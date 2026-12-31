# Transit Gateway Module

Creates an AWS Transit Gateway with VPC attachments and optional RAM sharing for cross-account connectivity.

## Features

- Transit Gateway with configurable ASN and routing
- Multiple VPC attachments via `for_each`
- RAM resource sharing for cross-account access
- DNS and VPN ECMP support
- Tier-based configuration

## Usage

### Basic (Single VPC)

```hcl
module "transit_gateway" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/transit-gateway?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  vpc_attachments = {
    main = {
      vpc_id     = module.vpc.id
      subnet_ids = module.vpc.private_subnet_ids
    }
  }
}
```

### Multiple VPCs (Standard)

```hcl
module "transit_gateway" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/transit-gateway?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_attachments = {
    app = {
      vpc_id     = module.app_vpc.id
      subnet_ids = module.app_vpc.private_subnet_ids
    }
    data = {
      vpc_id     = module.data_vpc.id
      subnet_ids = module.data_vpc.private_subnet_ids
    }
    mgmt = {
      vpc_id     = module.mgmt_vpc.id
      subnet_ids = module.mgmt_vpc.private_subnet_ids
    }
  }
}
```

### Cross-Account with RAM (Enterprise)

```hcl
module "transit_gateway" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/transit-gateway?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vpc_attachments = {
    shared_services = {
      vpc_id     = module.shared_vpc.id
      subnet_ids = module.shared_vpc.private_subnet_ids
    }
  }

  # RAM sharing enabled by default in enterprise tier
  ram_principals = [
    "123456789012",                                      # Dev account
    "234567890123",                                      # Staging account
    "arn:aws:organizations::111111111111:organization/o-abc123"  # Entire org
  ]
}
```

### Custom Configuration

```hcl
module "transit_gateway" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/transit-gateway?ref=main"

  name        = "myapp"
  environment = "production"

  amazon_side_asn                 = 65000
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"

  vpc_attachments = {
    app = {
      vpc_id               = module.app_vpc.id
      subnet_ids           = module.app_vpc.private_subnet_ids
      appliance_mode_support = true
      transit_gateway_default_route_table_association = false
      transit_gateway_default_route_table_propagation = false
    }
  }

  enable_ram_sharing            = true
  ram_principals                = ["123456789012"]
  ram_allow_external_principals = true
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Auto Accept Shared Attachments | No | Yes | Yes |
| DNS Support | Yes | Yes | Yes |
| RAM Sharing | No | No | Yes |

## Notes

### Cross-Account Attachments

When sharing via RAM, the remote account must accept the RAM share and then create a `aws_ec2_transit_gateway_vpc_attachment` in their account referencing this Transit Gateway ID.

### Route Tables

For advanced routing (e.g., hub-and-spoke, isolated VPCs), set `default_route_table_association = "disable"` and `default_route_table_propagation = "disable"`, then create custom route tables and associations externally.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| amazon_side_asn | Private ASN for the Amazon side of a BGP session (64512-65534 for 16-bit, or 4200000000-4294967294 for 32-bit) | `number` | `64512` | no |
| auto_accept_shared_attachments | Auto accept shared attachments (overrides tier default) | `bool` | `null` | no |
| default_route_table_association | Whether resource attachments are automatically associated with the default route table | `string` | `"enable"` | no |
| default_route_table_propagation | Whether resource attachments automatically propagate routes to the default route table | `string` | `"enable"` | no |
| dns_support | Enable DNS support on the Transit Gateway (overrides tier default) | `bool` | `null` | no |
| enable_ram_sharing | Enable RAM resource share for cross-account Transit Gateway sharing (overrides tier default) | `bool` | `null` | no |
| ram_allow_external_principals | Allow external principals (accounts outside the organization) in the RAM share | `bool` | `false` | no |
| ram_principals | List of principals (account IDs or organization ARN) to share the Transit Gateway with | `list(string)` | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| vpc_attachments | Map of VPC attachments to create | <pre>map(object({<br/>    vpc_id                                          = string<br/>    subnet_ids                                      = list(string)<br/>    appliance_mode_support                          = optional(bool, false)<br/>    dns_support                                     = optional(bool, true)<br/>    transit_gateway_default_route_table_association = optional(bool, true)<br/>    transit_gateway_default_route_table_propagation = optional(bool, true)<br/>    tags                                            = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| vpn_ecmp_support | Enable VPN ECMP (Equal Cost Multi-Path) support | `bool` | `true` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Transit Gateway ARN |
| association_default_route_table_id | Default association route table ID |
| config | Resolved configuration for this Transit Gateway |
| id | Transit Gateway ID |
| name | Transit Gateway name |
| owner_id | Transit Gateway owner account ID |
| propagation_default_route_table_id | Default propagation route table ID |
| ram_resource_share_arn | RAM resource share ARN (null if RAM sharing disabled) |
| vpc_attachment_ids | Map of VPC attachment keys to attachment IDs |
<!-- END_TF_DOCS -->
