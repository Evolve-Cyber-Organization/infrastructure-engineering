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

# Each module says which folder in the repo to publish, and which version.
# Bump a module's `version` and re-apply to publish a NEW version of ONLY that
# module: each map key is independent, so changing `vpc` never touches `rds`
# or `asg`. (See main.tf — the publisher is a per-module resource keyed here.)
variable "modules" {
  description = "Modules to publish: source folder + version"
  type = map(object({
    source_directory = string
    version          = optional(string, "1.0.0")
  }))
  default = {
    vpc = { 
      source_directory = "class1_modules/modules/vpc"
      version = "1.0.0" 
    }
    rds = { 
      source_directory = "class1_modules/modules/rds"
      version = "1.0.0" 
    }
    asg = { 
      source_directory = "class1_modules/modules/asg" 
      version = "1.0.0"
    }
  }
}
