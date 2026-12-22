terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Reads the token from the GITHUB_TOKEN environment variable.
provider "github" {
  owner = var.github_owner
  token = var.github_token
}

# CloudFront only accepts ACM certificates from us-east-1
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "site" {
  source  = "cloudposse/cloudfront-s3-cdn/aws"
  version = "2.1.1"

  namespace = var.namespace
  stage     = var.stage
  name      = var.name

  # Private bucket, served only through CloudFront (OAC)
  website_enabled                    = false
  origin_access_type                 = "origin_access_control"
  block_origin_public_access_enabled = true
  s3_object_ownership                = "BucketOwnerEnforced"
  default_root_object                = "index.html"

  # Lets `terraform destroy` remove a non-empty bucket (fine for practice)
  origin_force_destroy = true

  # Skip access-log buckets to keep the config small
  cloudfront_access_logging_enabled = false

  # SPA-style fallback so missing paths return index.html
  custom_error_response = [
    {
      error_caching_min_ttl = 60
      error_code            = 403
      response_code         = 200
      response_page_path    = "/index.html"
    },
    {
      error_caching_min_ttl = 60
      error_code            = 404
      response_code         = 200
      response_page_path    = "/index.html"
    },
  ]

  # Custom domain: www.<root_domain>, certificate from dns.tf
  aliases             = [local.www_domain]
  acm_certificate_arn = aws_acm_certificate_validation.www.certificate_arn
}
