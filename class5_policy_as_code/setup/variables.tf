variable "organization" {
  description = "Your HCP Terraform organization name"
  type        = string
  default     = "Sadykov"
}

variable "project" {
  description = "Project whose workspaces the policies check (from class 3)"
  type        = string
  default     = "workspaces"
}

variable "github_repo" {
  description = "Your GitHub repo (owner/name)"
  type        = string
  default     = "Evolve-Cyber-Organization/infrastructure-engineering"
}
