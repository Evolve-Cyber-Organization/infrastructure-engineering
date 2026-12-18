# Three workspaces: infrastructure-dev, database-dev, application-dev
resource "tfe_workspace" "this" {
  for_each = toset(local.layers)

  name              = "${each.key}-${var.environment}"
  project_id        = data.tfe_project.workspaces.id
  working_directory = "class4_workspaces/${each.key}"
  trigger_patterns  = ["class4_workspaces/${each.key}/**/*"]
  queue_all_runs    = false

  vcs_repo {
    identifier                 = var.github_repo
    branch                     = "main"
    github_app_installation_id = data.tfe_github_app_installation.github.id
  }
}

# Workspace variables (Terraform variables, not environment variables)
resource "tfe_variable" "this" {
  for_each = local.workspace_vars

  workspace_id = tfe_workspace.this[each.value.layer].id
  category     = "terraform"
  key          = each.value.key
  value        = each.value.value
}

# Who may read whose state: database reads infrastructure; application reads both
resource "tfe_workspace_settings" "infrastructure" {
  workspace_id = tfe_workspace.this["infrastructure"].id
  remote_state_consumer_ids = [
    tfe_workspace.this["database"].id,
    tfe_workspace.this["application"].id,
  ]
}

resource "tfe_workspace_settings" "database" {
  workspace_id              = tfe_workspace.this["database"].id
  remote_state_consumer_ids = [tfe_workspace.this["application"].id]
}

# Run triggers: after infrastructure applies, plan database; after database, plan application
resource "tfe_run_trigger" "database" {
  workspace_id  = tfe_workspace.this["database"].id
  sourceable_id = tfe_workspace.this["infrastructure"].id
}

resource "tfe_run_trigger" "application" {
  workspace_id  = tfe_workspace.this["application"].id
  sourceable_id = tfe_workspace.this["database"].id
}
