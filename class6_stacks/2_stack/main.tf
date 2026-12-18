resource "tfe_project" "this" {
  name        = var.project_name
  description = "WordPress on AWS: infrastructure, database and application stacks"
}

resource "tfe_stack" "this" {
  for_each = var.stacks

  name              = each.key
  description       = each.value
  project_id        = tfe_project.this.id
  working_directory = "class6_stacks/stack_config/${each.key}"

  vcs_repo {
    identifier                 = var.github_repo
    branch                     = var.branch
    github_app_installation_id = data.tfe_github_app_installation.github.id
  }
}

# Lets the stacks in this project read the "ssh" variable set
resource "tfe_project_variable_set" "ssh" {
  project_id      = tfe_project.this.id
  variable_set_id = data.tfe_variable_set.ssh.id
}
