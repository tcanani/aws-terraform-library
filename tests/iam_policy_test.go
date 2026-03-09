package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestIAMPolicy(t *testing.T) {
	t.Parallel()

	opts := defaultTerraformOptions("./fixtures/iam-policy")
	opts.Vars["name"] = uniqueName("pol")
	opts.Vars["environment"] = "dev"
	opts.Vars["policy"] = `{
		"Version": "2012-10-17",
		"Statement": [{
			"Effect": "Allow",
			"Action": ["s3:GetObject"],
			"Resource": ["arn:aws:s3:::example-bucket/*"]
		}]
	}`

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	arn := terraform.Output(t, opts, "arn")
	assert.Contains(t, arn, "arn:aws:iam")
	assert.Contains(t, arn, "policy")

	name := terraform.Output(t, opts, "name")
	assert.Contains(t, name, "pol")

	policyID := terraform.Output(t, opts, "policy_id")
	assert.NotEmpty(t, policyID)
}
