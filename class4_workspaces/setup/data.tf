data "tfe_project" "workspaces" {
  name = var.project
}

data "tfe_github_app_installation" "github" {
  name = split("/", var.github_repo)[0]
}
