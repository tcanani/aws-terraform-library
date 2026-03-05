package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestS3Bucket(t *testing.T) {
	t.Parallel()

	opts := defaultTerraformOptions("./fixtures/s3-bucket")
	opts.Vars["name"] = uniqueName("s3")
	opts.Vars["environment"] = "dev"
	opts.Vars["tier"] = "starter"
	opts.Vars["force_destroy"] = true

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	id := terraform.Output(t, opts, "id")
	assert.NotEmpty(t, id)

	arn := terraform.Output(t, opts, "arn")
	assert.Contains(t, arn, "arn:aws:s3")

	bucket := terraform.Output(t, opts, "bucket")
	assert.NotEmpty(t, bucket)

	bucketDomain := terraform.Output(t, opts, "bucket_domain_name")
	assert.Contains(t, bucketDomain, ".s3.")
}
