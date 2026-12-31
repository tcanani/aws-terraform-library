# Enterprise Platform Example

Multi-account enterprise deployment using individual modules for maximum control.
Inspired by real-world enterprise platform architectures.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    MASTER ACCOUNT (Management)                  │
│  Organizations · SCPs · CloudTrail · Security Hub               │
└─────────────────────────────────────────────────────────────────┘
        │                                    │
        ▼                                    ▼
┌──────────────────────┐    ┌────────────────────────────────────┐
│   SHARED ACCOUNT     │    │        APP ACCOUNT (Workloads)     │
│                      │    │                                    │
│  VPC (10.100.0.0/16) │    │  VPC (10.21.0.0/16)               │
│  Transit Gateway ◄───┼────┼─ TGW Attachment                   │
│  (RAM shared)        │    │  EKS · 3x Aurora · Redis           │
│                      │    │  SQS · SNS · S3                    │
│  Centralized Backup  │◄───┼─ Backup cross-account copy        │
│  Vault + KMS         │    │  CloudWatch · Route53              │
│                      │    │                                    │
│  Bastion / VPN*      │    │  Account Baseline                  │
└──────────────────────┘    └────────────────────────────────────┘

* Client VPN not in library — use aws_ec2_client_vpn_endpoint
```

## Deploy Order

| Step | Account | Directory | Description |
|------|---------|-----------|-------------|
| 1 | Master | `master-account/` | Creates organization, OUs, accounts, SCPs, CloudTrail |
| 2 | Shared | `shared-account/` | Creates VPC, Transit Gateway (RAM), Backup vault |
| 3 | App | `app-account/` | Creates all workload resources (EKS, RDS, etc.) |

## Cross-Account Wiring

After deploying each account, pass outputs to the next:

| From | Output | To | Variable |
|------|--------|----|----------|
| master | `shared_account_id` | shared | provider credentials |
| master | `app_account_id` | app | provider credentials |
| shared | `transit_gateway_id` | app | `var.transit_gateway_id` |
| shared | `backup_vault_arn` | app | `var.backup_destination_vault_arn` |
| shared | `kms_backup_key_arn` | app | `var.shared_backup_kms_key_arn` |

## Key Patterns

- **Individual modules** (not compositions) for full customization
- **`for_each` for databases** — 3 Aurora clusters from a local map; add more by editing locals
- **`for_each` for SQS** — standard + FIFO queues; scale by adding to list
- **Database passwords** — RDS creates them in Secrets Manager, one secret per cluster
- **Cross-account Transit Gateway** via RAM sharing
- **Cross-account Backup** via vault copy action
- **Enterprise tier** throughout (`tier = "enterprise"`)

## Not in Library

These services are common in enterprise platforms but don't have library modules yet:

- **MSK** (Managed Streaming for Apache Kafka)
- **Client VPN** (AWS Client VPN endpoint)

Use native `aws_msk_cluster` and `aws_ec2_client_vpn_endpoint` resources if needed.
