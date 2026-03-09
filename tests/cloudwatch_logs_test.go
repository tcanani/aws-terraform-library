package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestCloudWatchLogs(t *testing.T) {
	t.Parallel()

	opts := defaultTerraformOptions("./fixtures/cloudwatch-logs")
	opts.Vars["name"] = uniqueName("cw")
	opts.Vars["environment"] = "dev"

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	arn := terraform.Output(t, opts, "arn")
	assert.Contains(t, arn, "arn:aws:logs")

	name := terraform.Output(t, opts, "name")
	assert.Contains(t, name, "cw")

	logGroupCount := terraform.Output(t, opts, "log_group_count")
	assert.Equal(t, "1", logGroupCount)
}
