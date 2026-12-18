variable "organization" {
  description = "Your HCP Terraform organization name"
  type        = string
  default     = "Sadykov"
}

variable "project" {
  description = "HCP Terraform project whose workspaces may use the role"
  type        = string
  default     = "workspaces"
}
