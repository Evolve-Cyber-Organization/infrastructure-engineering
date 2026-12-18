resource "tfe_project" "workspaces" {
  name        = var.project
  description = "Workspaces for classes 3, 4 and 5"
}

# A variable set: variables you define once and share with many workspaces
resource "tfe_variable_set" "aws_oidc" {
  name        = "aws-oidc"
  description = "Log in to AWS with OIDC (dynamic credentials)"
}

# Turns on dynamic AWS credentials for every run
resource "tfe_variable" "provider_auth" {
  variable_set_id = tfe_variable_set.aws_oidc.id
  category        = "env"
  key             = "TFC_AWS_PROVIDER_AUTH"
  value           = "true"
}

# Which IAM role to use
resource "tfe_variable" "run_role_arn" {
  variable_set_id = tfe_variable_set.aws_oidc.id
  category        = "env"
  key             = "TFC_AWS_RUN_ROLE_ARN"
  value           = data.terraform_remote_state.aws_oidc.outputs.role_arn
}

# Every workspace in the project gets the variable set
resource "tfe_project_variable_set" "aws_oidc" {
  project_id      = tfe_project.workspaces.id
  variable_set_id = tfe_variable_set.aws_oidc.id
}

# A tiny workspace to prove the login works
resource "tfe_workspace" "hello_aws" {
  name              = "hello-aws"
  project_id        = tfe_project.workspaces.id
  working_directory = "class3_oidc_variable_sets/hello_aws"
  trigger_patterns  = ["class3_oidc_variable_sets/hello_aws/**/*"]

  vcs_repo {
    identifier                 = var.github_repo
    branch                     = "main"
    github_app_installation_id = data.tfe_github_app_installation.github.id
  }
}

# ---------------------------------------------------------------------------
# SSH key for the WordPress web servers
# ---------------------------------------------------------------------------

# A new SSH key pair. The private key stays on your laptop (and in this
# folder's local state file). Only the public key goes to HCP Terraform.
resource "tls_private_key" "ssh" {
  algorithm = "ED25519"
}

resource "local_sensitive_file" "ssh_private_key" {
  filename        = pathexpand(var.ssh_key_file)
  content         = tls_private_key.ssh.private_key_openssh
  file_permission = "0600"
}

# A second variable set, for SSH. Workspaces get it through the project,
# and the stacks in class 6 read it with a `store "varset"` block.
resource "tfe_variable_set" "ssh" {
  name        = "ssh"
  description = "SSH public key and allowed address for the WordPress web servers"
}

resource "tfe_variable" "ssh_public_key" {
  variable_set_id = tfe_variable_set.ssh.id
  category        = "terraform"
  key             = "ssh_public_key"
  value           = trimspace(tls_private_key.ssh.public_key_openssh)
}

resource "tfe_variable" "ssh_allowed_cidr" {
  variable_set_id = tfe_variable_set.ssh.id
  category        = "terraform"
  key             = "ssh_allowed_cidr"
  value           = local.my_ip_cidr
}

resource "tfe_project_variable_set" "ssh" {
  project_id      = tfe_project.workspaces.id
  variable_set_id = tfe_variable_set.ssh.id
}
