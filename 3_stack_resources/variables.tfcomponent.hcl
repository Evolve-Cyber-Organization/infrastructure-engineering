variable "environment" {
  description = "Deployment name, used in resource names and tags"
  type        = string
}

variable "region" {
  description = "AWS region for this deployment"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for this deployment's VPC"
  type        = string
}

variable "role_arn" {
  description = "IAM role HCP Terraform assumes through OIDC"
  type        = string
}

variable "identity_token" {
  description = "OIDC token from the deployment's identity_token block"
  type        = string
  ephemeral   = true
}
