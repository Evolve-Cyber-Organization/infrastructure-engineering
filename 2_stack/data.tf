# Finds the Terraform Cloud GitHub App installed on the repo owner's GitHub account
data "tfe_github_app_installation" "github" {
  name = split("/", var.github_repo)[0]
}
