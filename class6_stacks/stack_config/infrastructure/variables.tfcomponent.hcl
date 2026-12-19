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

variable "vpc_cidr" {
  description = "CIDR block for this deployment's VPC"
  type        = string
}

variable "enable_nat" {
  description = "One NAT gateway, so servers in private subnets can reach the internet (~$0.045/hour)"
  type        = bool
  default     = false
}
