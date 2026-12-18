# Finds the Terraform Cloud GitHub App installed on the repo owner's GitHub account
data "tfe_github_app_installation" "github" {
  name = split("/", var.github_repo)[0]
}

resource "tfe_project" "this" {
  name        = var.project_name
  description = "VPC, RDS and app SG for terraform-cloud-demo2"
}

# The three tiers are deployed as one Terraform Stack (see ../stack_config)
resource "tfe_stack" "three_tier" {
  name              = "three-tier-stack"
  description       = "VPC, DB subnet group and app SG as one stack with dev/prod deployments"
  project_id        = tfe_project.this.id
  working_directory = "stack_config"

  vcs_repo {
    identifier                 = var.github_repo
    branch                     = var.branch
    github_app_installation_id = data.tfe_github_app_installation.github.id
  }
}
