package test

import (
	"fmt"
	"time"

	"github.com/gruntwork-io/terratest/modules/terraform"
)

const (
	awsRegion  = "us-east-1"
	awsProfile = "BureauIT"
	namePrefix = "tflib-test"
)

// uniqueName generates a unique resource name with a timestamp suffix to avoid collisions.
func uniqueName(resource string) string {
	return fmt.Sprintf("%s-%s-%d", namePrefix, resource, time.Now().Unix())
}

// defaultTerraformOptions returns base terraform.Options for a test fixture.
func defaultTerraformOptions(fixturePath string) *terraform.Options {
	return &terraform.Options{
		TerraformDir: fixturePath,
		Vars: map[string]interface{}{
			"aws_region":  awsRegion,
			"aws_profile": awsProfile,
		},
		NoColor: true,
	}
}
