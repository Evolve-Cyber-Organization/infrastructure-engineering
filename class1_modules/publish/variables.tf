variable "organization" {
  description = "Your HCP Terraform organization name."
  type        = string
}

variable "github_repo" {
  description = <<-EOT
    YOUR fork, as "owner/name" — e.g. "your-github-username/infrastructure-engineering".
    It must be a repo you can push tags to, so use your fork, not the class repo.
  EOT
  type        = string
}

# Each module to register: which folder in the repo holds it, and the git tag
# prefix that releases its versions. All three modules live in ONE repo, so each
# needs its own prefix — push `vpc-v1.1.0` and only `vpc` is published.
variable "modules" {
  description = "Modules to register: source folder + tag prefix."
  type = map(object({
    source_directory = string
    tag_prefix       = string
  }))
  default = {
    vpc = { source_directory = "class1_modules/modules/vpc", tag_prefix = "vpc-" }
    rds = { source_directory = "class1_modules/modules/rds", tag_prefix = "rds-" }
    asg = { source_directory = "class1_modules/modules/asg", tag_prefix = "asg-" }
  }
}
