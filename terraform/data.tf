# GitHub Actions OIDC provider: owned by bootstrap/, looked up here.
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

data "github_user" "owner" {
  username = var.github_owner
}

data "github_repository" "repo" {
  full_name = "${var.github_owner}/${var.github_repository_name}"
}

# Look up the existing hosted zone
data "aws_route53_zone" "root" {
  name         = var.root_domain
  private_zone = false
}
