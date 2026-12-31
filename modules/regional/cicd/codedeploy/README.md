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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/cicd/codedeploy?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/cicd/codedeploy?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/cicd/codedeploy?ref=main"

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
| alarm_configuration | CloudWatch alarm configuration for rollback | <pre>object({<br/>    alarms  = list(string)<br/>    enabled = bool<br/>  })</pre> | `null` | no |
| auto_rollback | Enable automatic rollback on deployment failure (overrides tier default) | `bool` | `null` | no |
| auto_rollback_events | Events that trigger automatic rollback | `list(string)` | <pre>[<br/>  "DEPLOYMENT_FAILURE"<br/>]</pre> | no |
| autoscaling_groups | Auto Scaling group names for deployment | `list(string)` | `[]` | no |
| compute_platform | Compute platform (Server, Lambda, or ECS) | `string` | `"Server"` | no |
| deployment_config_name | Deployment configuration name (defaults to the all-at-once configuration of the compute platform) | `string` | `null` | no |
| deployment_option | Deployment option WITH_TRAFFIC_CONTROL or WITHOUT_TRAFFIC_CONTROL (overrides tier default) | `string` | `null` | no |
| deployment_type | Deployment type IN_PLACE or BLUE_GREEN (overrides tier default) | `string` | `null` | no |
| ec2_tag_filters | EC2 tag filters for deployment target | <pre>list(object({<br/>    key   = string<br/>    type  = string<br/>    value = string<br/>  }))</pre> | `[]` | no |
| ecs_service | ECS service deployment target | <pre>object({<br/>    cluster_name = string<br/>    service_name = string<br/>  })</pre> | `null` | no |
| enabled | Enable CodeDeploy resources (overrides tier default) | `bool` | `null` | no |
| minimum_healthy_hosts_type | Minimum healthy hosts type HOST_COUNT or FLEET_PERCENT (overrides tier default) | `string` | `null` | no |
| minimum_healthy_hosts_value | Minimum healthy hosts value (overrides tier default) | `number` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| target_group_name | ALB target group name for traffic routing | `string` | `null` | no |
| target_group_pair | Blue/green deployment target group pair configuration | <pre>object({<br/>    prod_target_group = string<br/>    test_target_group = string<br/>    prod_listener_arn = string<br/>    test_listener_arn = optional(string)<br/>  })</pre> | `null` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| trigger_sns_topic_arn | SNS topic ARN for deployment notifications | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | CodeDeploy deployment group ARN |
| config | Resolved configuration for this CodeDeploy application |
| deployment_group_name | CodeDeploy deployment group name |
| id | CodeDeploy application ID |
| name | CodeDeploy application name |
| service_role_arn | CodeDeploy IAM service role ARN |
<!-- END_TF_DOCS -->
