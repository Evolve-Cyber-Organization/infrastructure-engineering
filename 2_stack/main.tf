resource "tfe_project" "this" {
  name        = var.project_name
  description = "WordPress on AWS: infrastructure, database and application stacks"
}

resource "tfe_stack" "this" {
  for_each = var.stacks

  name              = each.key
  description       = each.value
  project_id        = tfe_project.this.id
  working_directory = "stack_config/${each.key}"

  vcs_repo {
    identifier                 = var.github_repo
    branch                     = var.branch
    github_app_installation_id = data.tfe_github_app_installation.github.id
  }
}

# The application stack used to be called "wordpress"; rename it in place (safe to delete after one apply)
moved {
  from = tfe_stack.this["wordpress"]
  to   = tfe_stack.this["application"]
}
