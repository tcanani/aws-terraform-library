package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestDynamoDB(t *testing.T) {
	t.Parallel()

	opts := defaultTerraformOptions("./fixtures/dynamodb")
	opts.Vars["name"] = uniqueName("ddb")
	opts.Vars["environment"] = "dev"
	opts.Vars["hash_key"] = "id"

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	arn := terraform.Output(t, opts, "arn")
	assert.Contains(t, arn, "arn:aws:dynamodb")

	name := terraform.Output(t, opts, "name")
	assert.Contains(t, name, "ddb")

	hashKey := terraform.Output(t, opts, "hash_key")
	assert.Equal(t, "id", hashKey)
}
