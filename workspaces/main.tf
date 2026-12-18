resource "tfe_project" "this" {
  name        = var.project_name
  description = "VPC, RDS and ASG workspaces for terraform-cloud-demo2"
}

resource "tfe_workspace" "this" {
  for_each = var.workspaces

  name              = each.key
  project_id        = tfe_project.this.id
  working_directory = each.value.working_directory
  terraform_version = "latest"
  auto_apply        = true
  queue_all_runs    = false

  # Only trigger runs when files in this workspace's folder change
  trigger_patterns = ["${each.value.working_directory}/**/*"]

  vcs_repo {
    identifier                 = var.github_repo
    branch                     = var.branch
    github_app_installation_id = var.github_app_installation_id
  }

  tag_names = ["terraform-cloud-demo", "managedby-devops"]
}

# Lets downstream workspaces read this one's outputs via terraform_remote_state
resource "tfe_workspace_settings" "this" {
  for_each = tfe_workspace.this

  workspace_id        = each.value.id
  execution_mode      = "remote"
  global_remote_state = true
}

locals {
  run_triggers = merge([
    for ws, cfg in var.workspaces : {
      for src in cfg.triggered_by : "${src}-to-${ws}" => {
        workspace = ws
        source    = src
      }
    }
  ]...)
}

# A successful apply in the source workspace queues a run in the downstream one
resource "tfe_run_trigger" "chain" {
  for_each = local.run_triggers

  workspace_id  = tfe_workspace.this[each.value.workspace].id
  sourceable_id = tfe_workspace.this[each.value.source].id
}

# Terraform Stack for the same three tiers (see ../stack), in the same project
resource "tfe_stack" "three_tier" {
  name              = "three-tier-stack"
  description       = "VPC, DB subnet group and app SG as one stack with dev/prod deployments"
  project_id        = tfe_project.this.id
  working_directory = "stack"

  vcs_repo {
    identifier                 = var.github_repo
    branch                     = var.branch
    github_app_installation_id = var.github_app_installation_id
  }
}
