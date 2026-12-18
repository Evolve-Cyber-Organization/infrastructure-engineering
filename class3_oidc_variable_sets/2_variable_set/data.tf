# Reads the role ARN from 1_aws_oidc's state file, so you do not have to copy it
data "terraform_remote_state" "aws_oidc" {
  backend = "local"

  config = {
    path = "../1_aws_oidc/terraform.tfstate"
  }
}

data "tfe_github_app_installation" "github" {
  name = split("/", var.github_repo)[0]
}

# Your laptop's public IP address. Only this address may SSH to the web servers.
data "http" "my_ip" {
  url = "https://checkip.amazonaws.com"
}
