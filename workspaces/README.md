# workspaces

Creates the Terraform Cloud project `three-tier` and the Terraform Stack
`three-tier-stack` inside it, connected to this repo's `stack/` folder on GitHub.

## Usage

```bash
export TFE_TOKEN=<your TFC user/team token>   # or: terraform login
terraform init
terraform apply
```

The stack connects to GitHub through the Terraform Cloud GitHub App installed on
`farrukh90` (`github_app_installation_id = ghain-kKqoNNpkfhaDj1My`). If the repo moves
to another account, pass that account's installation ID with
`-var="github_app_installation_id=ghain-..."`.

AWS access is not configured here: the stack uses OIDC (see `../stack/bootstrap`).
