# CodeDeploy Module

Creates an AWS CodeDeploy application and deployment group with IAM role, supporting Server, Lambda, and ECS compute platforms with in-place and blue/green deployment strategies.

## Features

- CodeDeploy application and deployment group
- Automatic IAM role with managed policy attachment
- In-place and blue/green deployment strategies
- EC2 tag filters and Auto Scaling group targeting
- ECS service deployment support
- ALB target group and target group pair (blue/green) integration
- Automatic rollback on deployment failure
- SNS deployment notifications
- CloudWatch alarm-based rollback
- Conditional creation via `enabled` flag

## Usage

### Basic In-Place (with tier)

```hcl
module "codedeploy" {
  source = "../../modules/regional/cicd/codedeploy"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  ec2_tag_filters = [
    {
      key   = "Application"
      type  = "KEY_AND_VALUE"
      value = "myapp"
    }
  ]
}
```

### Blue/Green with ALB

```hcl
module "codedeploy" {
  source = "../../modules/regional/cicd/codedeploy"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  autoscaling_groups = [module.asg.name]

  target_group_pair = {
    prod_target_group = "myapp-prod-tg"
    test_target_group = "myapp-test-tg"
    prod_listener_arn = module.alb.config.listener_arns["443"]
    test_listener_arn = null
  }
}
```

### ECS Deployment

```hcl
module "codedeploy" {
  source = "../../modules/regional/cicd/codedeploy"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  compute_platform = "ECS"

  ecs_service = {
    cluster_name = module.ecs_cluster.name
    service_name = module.ecs_service.name
  }

  target_group_pair = {
    prod_target_group = "myapp-blue-tg"
    test_target_group = "myapp-green-tg"
    prod_listener_arn = module.alb.config.listener_arns["443"]
    test_listener_arn = module.alb.config.listener_arns["8443"]
  }

  trigger_sns_topic_arn = module.sns.arn
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|------|---------|----------|------------|
| Enabled | No | Yes | Yes | Yes |
| Deployment Type | IN_PLACE | IN_PLACE | BLUE_GREEN | BLUE_GREEN |
| Traffic Control | No | No | Yes | Yes |
| Min Healthy Hosts | 0 (count) | 0 (count) | 50% (fleet) | 75% (fleet) |
| Auto Rollback | No | Yes | Yes | Yes |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| enabled | Enable CodeDeploy | `bool` | tier default | no |
| compute_platform | Compute platform | `string` | `"Server"` | no |
| deployment_type | Deployment type | `string` | tier default | no |
| deployment_option | Deployment option | `string` | tier default (Server), `WITH_TRAFFIC_CONTROL` (ECS, Lambda) | no |
| deployment_config_name | Deployment configuration name | `string` | all-at-once for the compute platform | no |
| minimum_healthy_hosts_type | Min healthy type | `string` | tier default | no |
| minimum_healthy_hosts_value | Min healthy value | `number` | tier default | no |
| auto_rollback | Enable auto rollback | `bool` | tier default | no |
| auto_rollback_events | Rollback trigger events | `list(string)` | `["DEPLOYMENT_FAILURE"]` | no |
| ec2_tag_filters | EC2 tag filters | `list(object)` | `[]` | no |
| autoscaling_groups | ASG names | `list(string)` | `[]` | no |
| ecs_service | ECS service target | `object` | `null` | no |
| target_group_name | ALB target group name | `string` | `null` | no |
| target_group_pair | Blue/green target group pair | `object` | `null` | no |
| trigger_sns_topic_arn | SNS topic for notifications | `string` | `null` | no |
| alarm_configuration | CloudWatch alarm config | `object` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Application ID (empty if disabled) |
| arn | Deployment group ARN |
| name | Application name |
| deployment_group_name | Deployment group name |
| service_role_arn | IAM service role ARN |
| config | Resolved configuration (deployment_type, rollback, etc.) |
