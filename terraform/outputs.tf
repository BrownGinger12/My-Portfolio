output "site_url" {
  value = "https://${module.site.cf_domain_name}"
}

output "bucket" {
  value = module.site.s3_bucket
}

output "distribution_id" {
  value = module.site.cf_id
}

output "www_url" {
  value = "https://${local.www_domain}"
}

output "deploy_role_arn" {
  value = aws_iam_role.github_deploy.arn
}
