variable "organization" {
  description = "Your HCP Terraform organization name"
  type        = string
  default     = "Sadykov"
}

variable "github_repo" {
  description = "Your GitHub repo (owner/name) that holds the modules"
  type        = string
  default     = "Evolve-Cyber-Organization/infrastructure-engineering"
}

# Module name => folder in the repo
variable "modules" {
  description = "Modules to publish"
  type        = map(string)
  default = {
    vpc = "class1_modules/modules/vpc"
    rds = "class1_modules/modules/rds"
    asg = "class1_modules/modules/asg"
  }
}
