variable "organization" {
  description = "Your HCP Terraform organization name"
  type        = string
  default     = "Sadykov"
}

variable "project" {
  description = "Project created in class 3. It already has the aws-oidc variable set."
  type        = string
  default     = "workspaces"
}

variable "github_repo" {
  description = "Your GitHub repo (owner/name)"
  type        = string
  default     = "Evolve-Cyber-Organization/infrastructure-engineering"
}

variable "environment" {
  description = "Environment these workspaces build"
  type        = string
  default     = "dev"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.50.0.0/16"
}
