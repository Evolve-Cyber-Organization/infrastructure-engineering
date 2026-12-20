# Finds the "HCP Terraform" GitHub App installed on your GitHub account, so the
# registry can read your fork. You install it once when you connect GitHub to
# your HCP org (see the README). `name` is the GitHub account that owns the fork.
data "tfe_github_app_installation" "github" {
  name = split("/", var.github_repo)[0]
}
