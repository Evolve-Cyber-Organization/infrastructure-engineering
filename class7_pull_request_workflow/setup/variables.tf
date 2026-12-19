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
