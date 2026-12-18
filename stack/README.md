# stack

The same three tiers as the `vpc` / `rds` / `asg` workspaces, as one HCP Terraform
Stack (`three-tier-stack` in the `three-tier` project) with two deployments:

| Deployment | Region    | VPC CIDR     |
|------------|-----------|--------------|
| dev        | us-east-1 | 10.10.0.0/16 |
| prod       | us-east-2 | 10.20.0.0/16 |

Components (`vpc` -> `rds`, `sg`) pass outputs to each other directly, so there is
no `terraform_remote_state` and no run triggers. AWS access uses OIDC, with no
static keys.

## Files

- `providers.tfcomponent.hcl`: the AWS provider, which assumes the role via OIDC
- `variables.tfcomponent.hcl` / `outputs.tfcomponent.hcl`: stack inputs and outputs
- `components.tfcomponent.hcl`: the three components
- `deployments.tfdeploy.hcl`: dev/prod deployments and the OIDC token
- `modules/`: component modules (no provider blocks, which Stacks requires)
- `bootstrap/`: plain Terraform that creates the IAM OIDC provider and role (run once)
- `.terraform.lock.hcl`: required by Stacks; commit it

## Setup

1. Create the AWS trust (once, with your own AWS credentials):
   ```bash
   cd stack/bootstrap && terraform init && terraform apply
   ```
2. Create the stack in HCP Terraform: `cd workspaces && terraform apply`
   (`tfe_stack.three_tier`).
3. Push to `main`. HCP Terraform fetches the config and plans both deployments.
   Approve each one in the UI.

## Working locally

```bash
terraform stacks init      # after changing provider versions (add -upgrade)
terraform stacks validate
terraform stacks fmt
```
