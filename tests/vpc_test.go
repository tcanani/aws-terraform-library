package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestVPC(t *testing.T) {
	t.Parallel()

	opts := defaultTerraformOptions("./fixtures/vpc")
	opts.Vars["name"] = uniqueName("vpc")
	opts.Vars["environment"] = "dev"
	opts.Vars["tier"] = "basic"

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	id := terraform.Output(t, opts, "id")
	assert.NotEmpty(t, id)

	arn := terraform.Output(t, opts, "arn")
	assert.Contains(t, arn, "arn:aws:ec2")

	name := terraform.Output(t, opts, "name")
	assert.Contains(t, name, "vpc")

	cidrBlock := terraform.Output(t, opts, "cidr_block")
	assert.Equal(t, "10.0.0.0/16", cidrBlock)

	// Basic tier = 2 AZs
	publicSubnets := terraform.OutputList(t, opts, "public_subnet_ids")
	assert.Len(t, publicSubnets, 2)
}
