# Messaging Stack

Deploys an SNS topic with SQS queue subscription and dead-letter queue using the messaging-stack composition. Ideal for decoupled microservice communication patterns.

## What's Included

- SNS topic with email and SQS subscriptions
- SQS queue auto-subscribed to the SNS topic
- SQS dead-letter queue for failed messages
- Optional EventBridge integration (commented out)

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)

## Usage

```bash
terraform init
terraform plan -var="notification_email=your@email.com"
terraform apply -var="notification_email=your@email.com"
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

Minimal -- SNS and SQS are pay-per-request with generous free tiers. Effectively free at low volumes.
