variable "organization" {
  description = "Your HCP Terraform organization name"
  type        = string
  default     = "Sadykov"
}

variable "project" {
  description = "HCP Terraform project that holds the stacks"
  type        = string
  default     = "wordpress"
}

variable "stacks" {
  description = "Stacks in the project that may use the AWS role"
  type        = list(string)
  default     = ["infrastructure", "database", "application"]
}
