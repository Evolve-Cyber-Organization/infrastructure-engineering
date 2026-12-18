# workspaces

Creates the Terraform Cloud workspaces (`vpc`, `rds`, `asg`) for this repo, connected
to GitHub with run triggers chaining `vpc -> rds -> asg`.

## Usage

```bash
export TFE_TOKEN=<your TFC user/team token>   # or: terraform login
terraform init
terraform apply -var="oauth_token_id=ot-XXXXXXXXXXXX"
```

Find `oauth_token_id` under Organization Settings > Version Control > Providers.

AWS credentials are not set here. Add them to each workspace (or a variable set) as
`AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` environment variables.

If the `vpc`/`rds`/`asg` workspaces already exist, import them first:

```bash
terraform import 'tfe_workspace.this["vpc"]' Sadykov/vpc
```
