# A policy set read from the policies/ folder in GitHub.
# A push that changes a policy updates the set automatically.
resource "tfe_policy_set" "wordpress" {
  name          = "wordpress-rules"
  description   = "Rules for the WordPress workspaces"
  kind          = "sentinel"
  policies_path = "class5_policy_as_code/policies"

  vcs_repo {
    identifier                 = var.github_repo
    branch                     = "main"
    github_app_installation_id = data.tfe_github_app_installation.github.id
  }
}

# Check every workspace in the project
resource "tfe_project_policy_set" "workspaces" {
  policy_set_id = tfe_policy_set.wordpress.id
  project_id    = data.tfe_project.workspaces.id
}
