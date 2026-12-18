# Finds the Terraform Cloud GitHub App installed on the repo owner's GitHub account
data "tfe_github_app_installation" "github" {
  name = split("/", var.github_repo)[0]
}

# The "ssh" variable set from class 3
data "tfe_variable_set" "ssh" {
  name = "ssh"
}
