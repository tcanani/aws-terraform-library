# GitHub Actions CI/CD Templates

Reference templates for deploying applications to infrastructure provisioned by this library.

## Authentication

All templates use **OIDC federation** (OpenID Connect) to authenticate with AWS. This eliminates the need for long-lived AWS credentials stored as GitHub secrets.

### Prerequisites

1. **Create the OIDC IAM role** using the provided `oidc-role.tf`:

   ```bash
   cd docs/ci-cd-templates/github-actions
   terraform init
   terraform apply -var="github_org=myorg" -var="github_repo=myrepo"
   ```

2. **Attach deployment-specific policies** to the created role (e.g., ECS, ECR, Lambda, S3 permissions).

3. **Store the role ARN** as a GitHub Actions secret named `AWS_ROLE_ARN`.

## Available Templates

| Template | Description | Use Case |
|----------|-------------|----------|
| `deploy-to-ecs.yml` | Build Docker image, push to ECR, update ECS service | Container workloads on ECS Fargate/EC2 |
| `deploy-to-eks.yml` | Build Docker image, push to ECR, deploy to EKS via kubectl | Kubernetes workloads on EKS |
| `deploy-lambda.yml` | Package and deploy Lambda function code | Serverless workloads |
| `terraform-plan-apply.yml` | Plan on PR, apply on merge to main | Infrastructure changes |

## Usage

1. Copy the desired template to your repository's `.github/workflows/` directory.
2. Update the `env:` section with your resource names and AWS region.
3. Ensure the OIDC role has the required permissions for the target service.

## Required IAM Permissions by Template

### deploy-to-ecs.yml
- `ecr:GetAuthorizationToken`, `ecr:BatchCheckLayerAvailability`, `ecr:PutImage`, etc.
- `ecs:DescribeTaskDefinition`, `ecs:RegisterTaskDefinition`, `ecs:UpdateService`, `ecs:DescribeServices`
- `iam:PassRole` (for ECS task execution role)

### deploy-to-eks.yml
- `ecr:*` (same as ECS)
- `eks:DescribeCluster`, `eks:ListClusters`
- Kubernetes RBAC configured for the role ARN

### deploy-lambda.yml
- `lambda:UpdateFunctionCode`, `lambda:GetFunction`

### terraform-plan-apply.yml
- Permissions depend on the resources being managed
- At minimum: `s3:*` and `dynamodb:*` for the state backend
