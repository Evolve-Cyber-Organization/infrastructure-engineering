# Two workspaces, pr-demo-dev and pr-demo-prod, reading the same folder
resource "tfe_workspace" "this" {
  for_each = local.environments

  name              = "pr-demo-${each.key}"
  project_id        = data.tfe_project.workspaces.id
  working_directory = "class7_pull_request_workflow/app"
  trigger_patterns  = ["class7_pull_request_workflow/app/**/*"]
  queue_all_runs    = false

  # A merge to main starts a real run. dev applies by itself, prod waits.
  auto_apply = each.value.auto_apply

  # A pull request starts a plan-only run (a "speculative plan") and posts the result on the PR
  speculative_enabled = true

  vcs_repo {
    identifier                 = var.github_repo
    branch                     = "main"
    github_app_installation_id = data.tfe_github_app_installation.github.id
  }
}

resource "tfe_variable" "environment" {
  for_each = local.environments

  workspace_id = tfe_workspace.this[each.key].id
  category     = "terraform"
  key          = "environment"
  value        = each.key
}
