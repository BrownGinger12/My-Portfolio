locals {
  # prod serves www.<root_domain>; other stages get <stage>.<root_domain>
  # (e.g. dev.<root_domain>), so environments never claim the same alias.
  www_domain = var.stage == "prod" ? "www.${var.root_domain}" : "${var.stage}.${var.root_domain}"

  repository = "${var.github_owner}@${data.github_user.owner.id}/${var.github_repository_name}@${data.github_repository.repo.repo_id}"

  ci_environments = {
    dev = {
      subjects = [
        "repo:${local.repository}:environment:dev",
        "repo:${local.repository}:pull_request",
      ]
    }
    prod = {
      subjects = [
        "repo:${local.repository}:environment:prod",
        "repo:${local.repository}:pull_request",
      ]
    }
  }

  # This apply's stage (dev or prod).
  ci_subjects = local.ci_environments[var.stage].subjects

  github_oidc_arn = data.aws_iam_openid_connect_provider.github.arn
}
