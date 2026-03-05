package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestSSMParameter(t *testing.T) {
	t.Parallel()

	paramName := "/" + uniqueName("ssm") + "/test-key"

	opts := defaultTerraformOptions("./fixtures/ssm-parameter")
	opts.Vars["name"] = uniqueName("ssm")
	opts.Vars["environment"] = "dev"
	opts.Vars["parameter_name"] = paramName
	opts.Vars["value"] = "test-value-123"
	opts.Vars["type"] = "String"

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	arn := terraform.Output(t, opts, "arn")
	assert.Contains(t, arn, "arn:aws:ssm")

	name := terraform.Output(t, opts, "name")
	assert.NotEmpty(t, name)
}
