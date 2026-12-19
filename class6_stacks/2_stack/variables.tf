variable "organization" {
  description = "Your HCP Terraform organization name"
  type        = string
  default     = "Sadykov"
}

variable "project_name" {
  description = "HCP Terraform project that holds the stacks"
  type        = string
  default     = "wordpress"
}

variable "github_repo" {
  description = "Your GitHub repo (owner/name) that the stacks read code from"
  type        = string
  default     = "Evolve-Cyber-Organization/infrastructure-engineering"
}

variable "branch" {
  description = "Branch the stacks watch"
  type        = string
  default     = "main"
}

# Stack name => what it builds. Each stack reads stack_config/<name>.
variable "stacks" {
  description = "Stacks to create"
  type        = map(string)
  default = {
    infrastructure = "VPC and subnets for dev, qa and prod"
    database       = "MySQL (RDS) for WordPress. Reads the VPC from the infrastructure stack."
    application    = "WordPress web server. Reads the VPC and the database from the other stacks."
  }
}
