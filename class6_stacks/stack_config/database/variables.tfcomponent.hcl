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

variable "vpc_cidr" {
  description = "VPC CIDR from the infrastructure stack. Only the VPC may reach MySQL."
  type        = string
}

variable "private_subnets" {
  description = "Private subnets from the infrastructure stack. The database lives here."
  type        = list(string)
}
