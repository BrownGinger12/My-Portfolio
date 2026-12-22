# GitHub Actions deploy access for this stage.
# The role can write only to this stage's site bucket and invalidate only
# this stage's distribution. Both come straight from module.site, so a
# renamed bucket or new distribution updates the role in the same apply.

data "aws_iam_policy_document" "github_assume" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.github_oidc_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = local.ci_subjects
    }
  }
}

resource "aws_iam_role" "github_deploy" {
  name               = "${var.namespace}-${var.stage}-github-deploy"
  assume_role_policy = data.aws_iam_policy_document.github_assume.json
}

# What `aws s3 sync <dir> s3://<bucket> --delete` and a cache
# invalidation need, on this stage's resources only.
data "aws_iam_policy_document" "site_deploy" {
  statement {
    sid       = "ListSiteBucket"
    actions   = ["s3:ListBucket"]
    resources = [module.site.s3_bucket_arn]
  }

  statement {
    sid       = "WriteSiteObjects"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${module.site.s3_bucket_arn}/*"]
  }

  statement {
    sid       = "InvalidateCache"
    actions   = ["cloudfront:CreateInvalidation"]
    resources = [module.site.cf_arn]
  }
}

resource "aws_iam_role_policy" "site_deploy" {
  name   = "site-deploy"
  role   = aws_iam_role.github_deploy.id
  policy = data.aws_iam_policy_document.site_deploy.json
}

# The GitHub environment for this stage, and the values the workflow needs.
resource "github_repository_environment" "this" {
  repository  = var.github_repository_name
  environment = var.stage
}

resource "github_actions_environment_variable" "this" {
  for_each = {
    AWS_DEPLOY_ROLE_ARN = aws_iam_role.github_deploy.arn
    S3_BUCKET           = module.site.s3_bucket
    CF_DISTRIBUTION_ID  = module.site.cf_id
  }

  repository    = var.github_repository_name
  environment   = github_repository_environment.this.environment
  variable_name = each.key
  value         = each.value
}
