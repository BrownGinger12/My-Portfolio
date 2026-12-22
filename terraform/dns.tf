# Look up the existing hosted zone
data "aws_route53_zone" "root" {
  name         = var.root_domain
  private_zone = false
}

locals {
  # prod serves www.<root_domain>; other stages get <stage>.<root_domain>
  # (e.g. dev.<root_domain>), so environments never claim the same alias.
  www_domain = var.stage == "prod" ? "www.${var.root_domain}" : "${var.stage}.${var.root_domain}"
}

# Certificate for www (must be in us-east-1 for CloudFront)
resource "aws_acm_certificate" "www" {
  provider          = aws.us_east_1
  domain_name       = local.www_domain
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "cert_validation" {
  for_each = {
    for o in aws_acm_certificate.www.domain_validation_options : o.domain_name => {
      name   = o.resource_record_name
      record = o.resource_record_value
      type   = o.resource_record_type
    }
  }

  zone_id         = data.aws_route53_zone.root.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "www" {
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.www.arn
  validation_record_fqdns = [for r in aws_route53_record.cert_validation : r.fqdn]
}

# www.<root_domain> -> CloudFront (Z2FDTNDATAQYW2 is CloudFront's fixed hosted zone ID)
resource "aws_route53_record" "www" {
  for_each = toset(["A", "AAAA"])

  zone_id = data.aws_route53_zone.root.zone_id
  name    = local.www_domain
  type    = each.value

  alias {
    name                   = module.site.cf_domain_name
    zone_id                = "Z2FDTNDATAQYW2"
    evaluate_target_health = false
  }
}
