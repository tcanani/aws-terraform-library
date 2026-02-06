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
  source = "../../modules/regional/networking/transit-gateway"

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
  source = "../../modules/regional/networking/transit-gateway"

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
  source = "../../modules/regional/networking/transit-gateway"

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
  source = "../../modules/regional/networking/transit-gateway"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment name | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| amazon_side_asn | BGP ASN for TGW | `number` | `64512` | no |
| auto_accept_shared_attachments | Auto accept shared attachments | `bool` | tier default | no |
| dns_support | Enable DNS support | `bool` | tier default | no |
| vpn_ecmp_support | Enable VPN ECMP | `bool` | `true` | no |
| default_route_table_association | Auto associate with default RT | `string` | `"enable"` | no |
| default_route_table_propagation | Auto propagate to default RT | `string` | `"enable"` | no |
| vpc_attachments | Map of VPC attachments | `map(object)` | `{}` | no |
| enable_ram_sharing | Enable RAM sharing | `bool` | tier default | no |
| ram_principals | Principals for RAM share | `list(string)` | `[]` | no |
| ram_allow_external_principals | Allow external principals | `bool` | `false` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Transit Gateway ID |
| arn | Transit Gateway ARN |
| name | Transit Gateway name |
| owner_id | Transit Gateway owner account ID |
| association_default_route_table_id | Default association route table ID |
| propagation_default_route_table_id | Default propagation route table ID |
| vpc_attachment_ids | Map of VPC attachment keys to IDs |
| ram_resource_share_arn | RAM resource share ARN |
| config | Resolved configuration summary |

## Notes

### Cross-Account Attachments

When sharing via RAM, the remote account must accept the RAM share and then create a `aws_ec2_transit_gateway_vpc_attachment` in their account referencing this Transit Gateway ID.

### Route Tables

For advanced routing (e.g., hub-and-spoke, isolated VPCs), set `default_route_table_association = "disable"` and `default_route_table_propagation = "disable"`, then create custom route tables and associations externally.
