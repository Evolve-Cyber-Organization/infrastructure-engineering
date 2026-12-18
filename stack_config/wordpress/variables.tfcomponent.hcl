variable "environment" {
  description = "Deployment name (dev, qa, prod), used in names and tags"
  type        = string
}

variable "region" {
  description = "AWS region for this deployment"
  type        = string
}

variable "role_arn" {
  description = "IAM role HCP Terraform assumes through OIDC"
  type        = string
}

variable "identity_token" {
  description = "OIDC token from the identity_token block"
  type        = string
  ephemeral   = true
}

variable "vpc_id" {
  description = "VPC from the infrastructure stack"
  type        = string
}

variable "public_subnets" {
  description = "Public subnets from the infrastructure stack. The web server lives here."
  type        = list(string)
}

variable "db_endpoint" {
  description = "Database host name from the database stack"
  type        = string
}

variable "db_password_secret_arn" {
  description = "Secret with the database password, from the database stack"
  type        = string
}
