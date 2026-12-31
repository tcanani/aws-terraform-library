# Integration Tests

[Terratest](https://terratest.gruntwork.io/) suite that applies modules on a real AWS account, checks their outputs and destroys everything.

These tests run by hand. The CI runs `terraform test` with a mocked provider instead, which needs no AWS account.

## Requirements

- [Go](https://go.dev/) >= 1.22
- [Terraform](https://www.terraform.io/) >= 1.14.0
- Credentials of an AWS **test** account

> **Warning:** these tests create and destroy real resources. Without `AWS_PROFILE` they use the default credentials of the machine, which may be production. Always set the profile of the test account.

## Running

```bash
cd tests

# Everything
AWS_PROFILE=<test-profile> go test -v -timeout 30m ./...

# One module
AWS_PROFILE=<test-profile> go test -v -run TestVPC -timeout 10m ./...
```

## Coverage

| Test | Module | Creates |
|------|--------|---------|
| `TestVPC` | `networking/vpc` | VPC, subnets, route tables, internet gateway |
| `TestSecurityGroup` | `security/security-group` | VPC and security group |
| `TestS3Bucket` | `storage/s3-bucket` | Encrypted, versioned bucket |
| `TestIAMRole` | `iam/iam-role` | Role trusted by Lambda |
| `TestSSMParameter` | `security/ssm-parameter` | String parameter |
| `TestIAMPolicy` | `iam/iam-policy` | Policy |
| `TestCloudWatchLogs` | `observability/cloudwatch-logs` | Log group |
| `TestSNSTopic` | `messaging/sns-topic` | Topic |
| `TestSQSQueue` | `messaging/sqs-queue` | Queue |
| `TestDynamoDB` | `data/dynamodb` | On-demand table |

These resources cost nothing or next to nothing for the few minutes they exist.

## Notes

- Names carry a timestamp, so runs do not collide.
- If a run is interrupted, resources may be left behind. Check the test account.
