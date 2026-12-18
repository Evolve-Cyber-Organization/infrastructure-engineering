variable "organization" {
  description = "Terraform Cloud organization"
  type        = string
  default     = "Sadykov"
}

variable "project_name" {
  description = "Terraform Cloud project the stack lives in"
  type        = string
  default     = "three-tier"
}

variable "github_repo" {
  description = "GitHub repo (owner/name) the stack pulls code from"
  type        = string
  default     = "farrukh90/terraform-cloud-demo2"
}

variable "branch" {
  description = "Branch the stack tracks"
  type        = string
  default     = "main"
}
