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
