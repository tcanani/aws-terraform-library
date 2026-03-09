package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestSQSQueue(t *testing.T) {
	t.Parallel()

	opts := defaultTerraformOptions("./fixtures/sqs-queue")
	opts.Vars["name"] = uniqueName("sqs")
	opts.Vars["environment"] = "dev"

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	arn := terraform.Output(t, opts, "arn")
	assert.Contains(t, arn, "arn:aws:sqs")

	name := terraform.Output(t, opts, "name")
	assert.Contains(t, name, "sqs")

	url := terraform.Output(t, opts, "url")
	assert.Contains(t, url, "sqs")
	assert.Contains(t, url, "amazonaws.com")
}
