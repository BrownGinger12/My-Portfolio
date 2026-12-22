output "bucket_name" {
  value = aws_s3_bucket.tfstate.id
}

output "backend_config_hcl" {
  description = "Paste this into terraform/backend.tf"
  value       = <<-EOT
    terraform {
      backend "s3" {
        bucket       = "${aws_s3_bucket.tfstate.id}"
        key          = "portfolio/terraform.tfstate"
        region       = "${var.aws_region}"
        use_lockfile = true
        encrypt      = true
      }
    }
  EOT
}
