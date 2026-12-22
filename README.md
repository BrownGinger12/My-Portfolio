# My Portfolio

A personal portfolio site built with React, Vite and Tailwind CSS. It is hosted on a private S3 bucket behind CloudFront. A GitHub Actions pipeline lints every pull request. Every merge is built and deployed to the matching environment (`dev` or `prod`) using OIDC, so no AWS access keys are stored anywhere.

![Architecture diagram](docs/architecture.png)

| Environment | URL | Deployed from |
| --- | --- | --- |
| Production | https://www.milescasilao.com | `main` |
| Development | https://dev.milescasilao.com | `dev` |

## Features

- **Automated CI/CD**: GitHub Actions lints pull requests, then builds and deploys merged changes
- **Branch-based environments**:
  - merges into `dev` deploy to the dev bucket
  - merges into `main` deploy to the prod bucket
- **Keyless AWS access**: the workflow assumes an IAM role through GitHub OIDC, so there are no long-lived AWS credentials in the repo or in GitHub secrets
- **Least-privilege deploy roles**:
  - each environment has its own IAM role
  - a role can only list, upload and delete objects in its own bucket, and invalidate its own CloudFront distribution
  - the dev role can't touch prod
- **Environment-scoped config**:
  - each GitHub environment (`dev`, `prod`) holds its own `AWS_DEPLOY_ROLE_ARN`, `S3_BUCKET` and `CF_DISTRIBUTION_ID`
  - Terraform creates these values, so nothing is copied by hand
- **Private S3 origin**: all public access is blocked on the bucket. Only CloudFront can read from it, through Origin Access Control (OAC).
- **Exact sync to S3**: `aws s3 sync --delete` uploads changed files and removes files that no longer exist in the build
- **Instant updates**: a CloudFront invalidation (`/*`) runs after every deploy, so visitors get the new version right away instead of a cached copy
- **HTTPS with a custom domain**: an ACM certificate, with Route 53 alias records pointing `www` and `dev` at CloudFront
- **SPA-friendly routing**: CloudFront returns `index.html` for 403 and 404 responses, so client-side routes work on refresh
- **Safe deploys**: concurrency groups make deploys to the same branch run one at a time, never overlapping
- **Path filtering**: the pipeline only runs when the website or the workflow file changes, so README or Terraform edits don't trigger a deploy

## Architecture

| Component | Purpose |
| --- | --- |
| GitHub Actions | Lints, builds and deploys the site |
| GitHub OIDC provider | Lets the workflow assume an AWS role without access keys |
| IAM deploy role (per env) | Grants S3 upload and CloudFront invalidation for one environment |
| S3 bucket (per env) | Private storage for the built site (`dist/`) |
| CloudFront (per env) | CDN and HTTPS entry point. Reads the bucket through OAC |
| ACM certificate | TLS certificate for the custom domain |
| Route 53 | DNS alias records pointing the domain at CloudFront |

### Traffic flow

```
Visitors:  Browser → Route 53 → CloudFront (HTTPS) → S3 bucket (private, OAC)
Deploys:   GitHub Actions → OIDC → IAM role → S3 sync + CloudFront invalidation
```

## CI/CD Pipeline

The workflow lives in [.github/workflows/deploy.yml](.github/workflows/deploy.yml).

| Event | Branch | Jobs |
| --- | --- | --- |
| Pull request | into `dev` or `main` | `lint` (`npm run lint`) |
| Push / merge | `dev` | `build` → `deploy` to **dev** |
| Push / merge | `main` | `build` → `deploy` to **prod** |

### What happens on a merge

1. **Build**: install dependencies with `npm ci`, run `npm run build`, and upload `dist/` as an artifact
2. **Pick the environment**: `main` maps to `prod`, and `dev` maps to `dev`
3. **Authenticate**: request an OIDC token and assume the environment's deploy role
4. **Upload**: `aws s3 sync dist s3://$S3_BUCKET --delete`
5. **Invalidate**: `aws cloudfront create-invalidation --paths "/*"`

### Branch workflow

```
feature branch ──PR──▶ dev ──PR──▶ main
       (lint)           │  (lint)    │
                        ▼            ▼
                   deploy dev   deploy prod
```

## Project Structure

```
.
├── .github/workflows/
│   └── deploy.yml          # CI/CD pipeline
├── portfolio/
│   └── portfolio-website/  # React + Vite + Tailwind app (builds to dist/)
└── terraform/              # S3, CloudFront, ACM, Route 53, IAM deploy roles,
    └── bootstrap/          # GitHub environments; bootstrap = remote state bucket
```

## Local Development

```bash
cd portfolio/portfolio-website
npm install
npm run dev      # start the dev server
npm run lint     # same check the PR job runs
npm run build    # production build into dist/
```

## Manual Deploy

You can also deploy from your machine with the AWS CLI. You need credentials that have access to the bucket.

```bash
cd portfolio/portfolio-website
npm run build
aws s3 sync dist s3://<bucket-name> --delete
aws cloudfront create-invalidation --distribution-id <distribution-id> --paths "/*"
```

## Infrastructure

Terraform provisions the AWS side and the GitHub environments, with one state per environment. In brief:

```bash
cd terraform
terraform init -backend-config=dev.backend.hcl -reconfigure
terraform apply -var-file=dev.tfvars
```

Always pair `dev.backend.hcl` with `dev.tfvars`, and `prod.backend.hcl` with `prod.tfvars`.

## Cost Notice

Under normal portfolio traffic this costs about **$0.50/month**. That is the Route 53 hosted zone fee. S3 storage is a few cents at most. CloudFront and ACM stay within the free tier.
