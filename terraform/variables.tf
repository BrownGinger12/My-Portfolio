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
