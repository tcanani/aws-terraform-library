package test

import (
	"fmt"
	"os"
	"time"

	"github.com/gruntwork-io/terratest/modules/terraform"
)

const (
	awsRegion  = "us-east-1"
	namePrefix = "tflib-test"
)

// uniqueName generates a unique resource name with a timestamp suffix to avoid collisions.
func uniqueName(resource string) string {
	return fmt.Sprintf("%s-%s-%d", namePrefix, resource, time.Now().Unix())
}

// defaultTerraformOptions returns base terraform.Options for a test fixture.
func defaultTerraformOptions(fixturePath string) *terraform.Options {
	vars := map[string]interface{}{
		"aws_region": awsRegion,
	}
	// Without AWS_PROFILE the provider uses its default credential chain.
	if profile := os.Getenv("AWS_PROFILE"); profile != "" {
		vars["aws_profile"] = profile
	}

	return &terraform.Options{
		TerraformDir: fixturePath,
		Vars:         vars,
		NoColor:      true,
	}
}
