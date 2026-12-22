variable "aws_region" {
  type    = string
  default = "ap-southeast-1"
}

variable "bucket_prefix" {
  description = "Prefix for the state bucket name; the account id is appended to keep it globally unique."
  type        = string
  default     = "portfolio-tfstate"
}
