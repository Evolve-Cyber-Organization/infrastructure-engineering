variable "organization" {
  description = "Your HCP Terraform organization name"
  type        = string
  default     = "Sadykov"
}

variable "project" {
  description = "Project for the workspaces in classes 3, 4 and 5"
  type        = string
  default     = "workspaces"
}

variable "github_repo" {
  description = "Your GitHub repo (owner/name)"
  type        = string
  default     = "Evolve-Cyber-Organization/infrastructure-engineering"
}

variable "ssh_key_file" {
  description = "Where to save your private SSH key on this laptop"
  type        = string
  default     = "~/.ssh/wordpress-class.pem"
}
