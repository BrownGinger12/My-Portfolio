terraform {
  # bucket/region/use_lockfile/encrypt are shared across environments.
  # `key` is deliberately left out here — it comes from prod.backend.hcl or
  # dev.backend.hcl via `terraform init -backend-config=<file>`, so each
  # environment gets its own state object in the same bucket.
  #
  # use_lockfile = true is S3-native locking (Terraform >= 1.10): a lock
  # file written to the bucket via conditional PUT. No DynamoDB table needed.
  backend "s3" {
    region       = "ap-southeast-1"
    use_lockfile = true
    encrypt      = true
  }
}
