# GitLab CI/CD Templates

Reference templates for deploying applications to infrastructure provisioned by this library.

## Authentication

All templates use **OIDC federation** (OpenID Connect) to authenticate with AWS. This eliminates the need for long-lived AWS credentials stored as CI/CD variables.

> **Note:** GitLab OIDC requires GitLab 15.7+ (SaaS or self-hosted).

### Prerequisites

1. **Create the OIDC IAM role** using the provided `oidc-role.tf`:

   ```bash
   cd docs/ci-cd-templates/gitlab-ci

   # For GitLab SaaS:
   terraform apply -var="gitlab_group=mygroup" -var="gitlab_project=myproject"

   # For self-hosted GitLab:
   terraform apply \
     -var="gitlab_group=mygroup" \
     -var="gitlab_project=myproject" \
     -var="gitlab_url=https://gitlab.example.com"
   ```

2. **Attach deployment-specific policies** to the created role (e.g., ECS, ECR, Lambda, S3 permissions).

3. **Store the role ARN** as a GitLab CI/CD variable named `AWS_ROLE_ARN` (masked, protected).

## Available Templates

| Template | Description | Use Case |
|----------|-------------|----------|
| `.gitlab-ci-ecs.yml` | Build Docker image, push to ECR, update ECS service | Container workloads on ECS Fargate/EC2 |
| `.gitlab-ci-eks.yml` | Build Docker image, push to ECR, deploy to EKS via kubectl | Kubernetes workloads on EKS |
| `.gitlab-ci-lambda.yml` | Package and deploy Lambda function code | Serverless workloads |
| `.gitlab-ci-terraform.yml` | Plan on MR, apply on merge to main | Infrastructure changes |

## Usage

1. Copy the desired template to your repository root as `.gitlab-ci.yml` (or include it).
2. Update the `variables:` section with your resource names and AWS region.
3. Define `AWS_ROLE_ARN` in your project's CI/CD variables.
4. Ensure the OIDC role has the required permissions for the target service.

## Authentication Pattern

All templates extend a shared `.aws-auth` hidden job that handles OIDC token exchange:

```yaml
.aws-auth:
  id_tokens:
    GITLAB_OIDC_TOKEN:
      aud: https://gitlab.com
  before_script:
    - >
      export $(printf "AWS_ACCESS_KEY_ID=%s AWS_SECRET_ACCESS_KEY=%s AWS_SESSION_TOKEN=%s"
      $(aws sts assume-role-with-web-identity
      --role-arn $AWS_ROLE_ARN
      --role-session-name "gitlab-${CI_PROJECT_ID}-${CI_PIPELINE_ID}"
      --web-identity-token $GITLAB_OIDC_TOKEN
      --duration-seconds 3600
      --query "Credentials.[AccessKeyId,SecretAccessKey,SessionToken]"
      --output text))
```

For self-hosted GitLab, update the `aud` value to match your instance URL.
