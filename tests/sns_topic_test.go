package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestSNSTopic(t *testing.T) {
	t.Parallel()

	opts := defaultTerraformOptions("./fixtures/sns-topic")
	opts.Vars["name"] = uniqueName("sns")
	opts.Vars["environment"] = "dev"

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	arn := terraform.Output(t, opts, "arn")
	assert.Contains(t, arn, "arn:aws:sns")

	name := terraform.Output(t, opts, "name")
	assert.Contains(t, name, "sns")

	id := terraform.Output(t, opts, "id")
	assert.Contains(t, id, "arn:aws:sns")
}
