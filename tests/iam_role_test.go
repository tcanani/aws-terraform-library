package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestIAMRole(t *testing.T) {
	t.Parallel()

	opts := defaultTerraformOptions("./fixtures/iam-role")
	opts.Vars["name"] = uniqueName("iam")
	opts.Vars["environment"] = "dev"
	opts.Vars["assume_role_policy"] = `{
		"Version": "2012-10-17",
		"Statement": [{
			"Effect": "Allow",
			"Principal": {"Service": "lambda.amazonaws.com"},
			"Action": "sts:AssumeRole"
		}]
	}`

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	arn := terraform.Output(t, opts, "arn")
	assert.Contains(t, arn, "arn:aws:iam")

	name := terraform.Output(t, opts, "name")
	assert.Contains(t, name, "iam")

	uniqueID := terraform.Output(t, opts, "unique_id")
	assert.NotEmpty(t, uniqueID)
}
