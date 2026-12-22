variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "namespace" {
  type    = string
  default = "portfolio"
}

variable "stage" {
  type    = string
  default = "prod"
}

variable "name" {
  type    = string
  default = "site"
}

variable "root_domain" {
  description = "Existing Route 53 hosted zone name (e.g. example.com). The site is served at www.<root_domain>."
  type        = string
}

variable "github_owner" {
  description = "GitHub user or organization that owns the repository."
  type        = string
  default     = "BrownGinger12"
}

variable "github_repository_name" {
  description = "GitHub repository name (without the owner)."
  type        = string
  default     = "My-Portfolio"
}

variable "github_token" {
  description = "GitHub personal access token with repo and workflow scopes. Can also be set via the GITHUB_TOKEN environment variable."
  type        = string
  sensitive   = true
}
