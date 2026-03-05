package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestSecurityGroup(t *testing.T) {
	t.Parallel()

	// First create a VPC to host the security group
	vpcOpts := defaultTerraformOptions("./fixtures/vpc")
	vpcOpts.Vars["name"] = uniqueName("sg-vpc")
	vpcOpts.Vars["environment"] = "dev"
	vpcOpts.Vars["tier"] = "basic"

	defer terraform.Destroy(t, vpcOpts)
	terraform.InitAndApply(t, vpcOpts)

	vpcID := terraform.Output(t, vpcOpts, "id")

	// Create the security group
	sgOpts := defaultTerraformOptions("./fixtures/security-group")
	sgOpts.Vars["name"] = uniqueName("sg")
	sgOpts.Vars["environment"] = "dev"
	sgOpts.Vars["vpc_id"] = vpcID
	sgOpts.Vars["type"] = "app"
	sgOpts.Vars["app_port"] = 80

	defer terraform.Destroy(t, sgOpts)
	terraform.InitAndApply(t, sgOpts)

	id := terraform.Output(t, sgOpts, "id")
	assert.NotEmpty(t, id)

	arn := terraform.Output(t, sgOpts, "arn")
	assert.Contains(t, arn, "arn:aws:ec2")

	outputVpcID := terraform.Output(t, sgOpts, "vpc_id")
	assert.Equal(t, vpcID, outputVpcID)

	sgType := terraform.Output(t, sgOpts, "type")
	assert.Equal(t, "app", sgType)
}
