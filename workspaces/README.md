# workspaces

Creates the Terraform Cloud project `three-tier` and, inside it, the workspaces (`vpc`, `rds`, `asg`) for this repo, connected
to GitHub with run triggers chaining `vpc -> rds -> asg`.

## Usage

```bash
export TFE_TOKEN=<your TFC user/team token>   # or: terraform login
terraform init
terraform apply
```

The workspaces connect to GitHub through the Terraform Cloud GitHub App installed on
`farrukh90` (`github_app_installation_id = ghain-kKqoNNpkfhaDj1My`). If the repo moves
to another account, pass that account's installation ID with
`-var="github_app_installation_id=ghain-..."`.

AWS credentials are not set here. Add them to each workspace (or a variable set) as
`AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` environment variables.

If the `vpc`/`rds`/`asg` workspaces already exist, import them first:

```bash
terraform import 'tfe_workspace.this["vpc"]' Sadykov/vpc
```
