#!/bin/bash
# =============================================================================
# Register all modules in HCP Terraform Private Registry
# =============================================================================
# Usage: ./register-modules.sh
# Requires: terraform login (token in ~/.terraform.d/credentials.tfrc.json)
# =============================================================================

set -euo pipefail

ORG="canani"
REPO="tcanani/aws-terraform-library"
OAUTH_TOKEN_ID="${TF_OAUTH_TOKEN_ID:?Set TF_OAUTH_TOKEN_ID environment variable}"
API_URL="https://app.terraform.io/api/v2"

# Get API token
TF_TOKEN=$(python3 -c "import json; print(json.load(open('$HOME/.terraform.d/credentials.tfrc.json'))['credentials']['app.terraform.io']['token'])")

# Module definitions: name|provider|tag_prefix|source_directory
MODULES=(
  # Regional - Networking
  "nat|aws|nat-|modules/regional/networking/nat"
  "transit-gateway|aws|transit-gateway-|modules/regional/networking/transit-gateway"
  "vpc-endpoints|aws|vpc-endpoints-|modules/regional/networking/vpc-endpoints"
  # Regional - Compute
  "ec2-asg|aws|ec2-asg-|modules/regional/compute/ec2-asg"
  "ec2-instance|aws|ec2-instance-|modules/regional/compute/ec2-instance"
  "ecr|aws|ecr-|modules/regional/compute/ecr"
  "ecs-cluster|aws|ecs-cluster-|modules/regional/compute/ecs-cluster"
  "ecs-service|aws|ecs-service-|modules/regional/compute/ecs-service"
  "eks-cluster|aws|eks-cluster-|modules/regional/compute/eks-cluster"
  "eks-node-group|aws|eks-node-group-|modules/regional/compute/eks-node-group"
  "eks-fargate-profile|aws|eks-fargate-profile-|modules/regional/compute/eks-fargate-profile"
  "eks-addons|aws|eks-addons-|modules/regional/compute/eks-addons"
  "lambda|aws|lambda-|modules/regional/compute/lambda"
  "api-gateway|aws|api-gateway-|modules/regional/compute/api-gateway"
  # Regional - Load Balancing
  "alb|aws|alb-|modules/regional/load-balancing/alb"
  "nlb|aws|nlb-|modules/regional/load-balancing/nlb"
  "target-group|aws|target-group-|modules/regional/load-balancing/target-group"
  # Regional - Data
  "rds-aurora|aws|rds-aurora-|modules/regional/data/rds-aurora"
  "rds-instance|aws|rds-instance-|modules/regional/data/rds-instance"
  "elasticache-redis|aws|elasticache-redis-|modules/regional/data/elasticache-redis"
  "dynamodb|aws|dynamodb-|modules/regional/data/dynamodb"
  # Regional - Messaging
  "sns-topic|aws|sns-topic-|modules/regional/messaging/sns-topic"
  "sqs-queue|aws|sqs-queue-|modules/regional/messaging/sqs-queue"
  "eventbridge|aws|eventbridge-|modules/regional/messaging/eventbridge"
  # Regional - Observability
  "cloudwatch-logs|aws|cloudwatch-logs-|modules/regional/observability/cloudwatch-logs"
  "cloudwatch-alarms|aws|cloudwatch-alarms-|modules/regional/observability/cloudwatch-alarms"
  "cloudwatch-dashboard|aws|cloudwatch-dashboard-|modules/regional/observability/cloudwatch-dashboard"
  # Regional - Secrets
  "secrets-manager|aws|secrets-manager-|modules/regional/secrets/secrets-manager"
  # Regional - Security
  "kms|aws|kms-|modules/regional/security/kms"
  "security-group|aws|security-group-|modules/regional/security/security-group"
  "acm|aws|acm-|modules/regional/security/acm"
  "waf|aws|waf-|modules/regional/security/waf"
  "guardduty|aws|guardduty-|modules/regional/security/guardduty"
  "cloudtrail|aws|cloudtrail-|modules/regional/security/cloudtrail"
  "backup-vault|aws|backup-vault-|modules/regional/security/backup-vault"
  "backup-plan|aws|backup-plan-|modules/regional/security/backup-plan"
  "security-hub|aws|security-hub-|modules/regional/security/security-hub"
  "config-rules|aws|config-rules-|modules/regional/security/config-rules"
  # Regional - Storage
  "s3-bucket|aws|s3-bucket-|modules/regional/storage/s3-bucket"
  "efs|aws|efs-|modules/regional/storage/efs"
  # Regional - CI/CD
  "codebuild|aws|codebuild-|modules/regional/cicd/codebuild"
  "codepipeline|aws|codepipeline-|modules/regional/cicd/codepipeline"
  "codedeploy|aws|codedeploy-|modules/regional/cicd/codedeploy"
  # Global - Account
  "organization|aws|organization-|modules/global/account/organization"
  "account-baseline|aws|account-baseline-|modules/global/account/account-baseline"
  # Global - CDN
  "cloudfront-alb|aws|cloudfront-alb-|modules/global/cdn/cloudfront-alb"
  # Global - DNS
  "route53-failover|aws|route53-failover-|modules/global/dns/route53-failover"
  "route53-zones|aws|route53-zones-|modules/global/dns/route53-zones"
  # Global - IAM
  "iam-role|aws|iam-role-|modules/global/iam/iam-role"
  "iam-policy|aws|iam-policy-|modules/global/iam/iam-policy"
  "sso-permission-set|aws|sso-permission-set-|modules/global/iam/sso-permission-set"
  "irsa|aws|irsa-|modules/global/iam/irsa"
  # Global - State
  "terraform-backend|aws|terraform-backend-|modules/global/state/terraform-backend"
  # Cross-Region
  "rds-global-cluster|aws|rds-global-cluster-|modules/cross-region/rds-global-cluster"
  "elasticache-global-datastore|aws|elasticache-global-datastore-|modules/cross-region/elasticache-global-datastore"
  "s3-replication|aws|s3-replication-|modules/cross-region/s3-replication"
  "secrets-replication|aws|secrets-replication-|modules/cross-region/secrets-replication"
  "backup-cross-region|aws|backup-cross-region-|modules/cross-region/backup-cross-region"
  "backup-cross-account|aws|backup-cross-account-|modules/cross-region/backup-cross-account"
  # Compositions
  "network-stack|aws|network-stack-|compositions/network-stack"
  "web-tier|aws|web-tier-|compositions/web-tier"
  "data-tier|aws|data-tier-|compositions/data-tier"
  "security-baseline|aws|security-baseline-|compositions/security-baseline"
  "container-tier|aws|container-tier-|compositions/container-tier"
  "serverless-tier|aws|serverless-tier-|compositions/serverless-tier"
  "backup-stack|aws|backup-stack-|compositions/backup-stack"
  "messaging-stack|aws|messaging-stack-|compositions/messaging-stack"
  "kubernetes-tier|aws|kubernetes-tier-|compositions/kubernetes-tier"
  "ci-cd-stack|aws|ci-cd-stack-|compositions/ci-cd-stack"
  # Blueprints
  "standalone-web-app|aws|standalone-web-app-|blueprints/standalone-web-app"
  "multi-account-foundation|aws|multi-account-foundation-|blueprints/multi-account-foundation"
)

SUCCESS=0
FAIL=0

for entry in "${MODULES[@]}"; do
  IFS='|' read -r name provider tag_prefix source_dir <<< "$entry"

  payload=$(cat <<EOFJ
{
  "data": {
    "type": "registry-modules",
    "attributes": {
      "name": "$name",
      "provider": "$provider",
      "vcs-repo": {
        "identifier": "$REPO",
        "oauth-token-id": "$OAUTH_TOKEN_ID",
        "display-identifier": "$REPO",
        "tags": true,
        "branch": "",
        "tag-prefix": "$tag_prefix",
        "source-directory": "$source_dir"
      }
    }
  }
}
EOFJ
)

  response=$(curl -s -w "\n%{http_code}" \
    --header "Authorization: Bearer $TF_TOKEN" \
    --header "Content-Type: application/vnd.api+json" \
    --request POST \
    "$API_URL/organizations/$ORG/registry-modules/vcs" \
    --data "$payload")

  http_code=$(echo "$response" | tail -1)
  body=$(echo "$response" | sed '$d')

  if [ "$http_code" = "201" ]; then
    echo "OK  $name ($provider) - registered"
    SUCCESS=$((SUCCESS + 1))
  else
    error=$(echo "$body" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('errors',[{}])[0].get('detail','unknown'))" 2>/dev/null || echo "HTTP $http_code")
    echo "ERR $name ($provider) - $error"
    FAIL=$((FAIL + 1))
  fi

  # Small delay to avoid rate limiting
  sleep 0.5
done

echo ""
echo "Done: $SUCCESS registered, $FAIL failed (total: ${#MODULES[@]})"
