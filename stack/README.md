# Terraform Stack: three-tier

This stack builds a small network in AWS:

1. **VPC**: a private network with 3 public and 3 private subnets
2. **DB subnet group**: tells RDS which subnets a database may use
3. **Security group**: a firewall for the app servers

It builds this **twice**, once for `dev` (us-east-1) and once for `prod` (us-east-2),
from the same code.

## Words to know

| Word | Meaning |
|------|---------|
| **Module** | A folder of Terraform code you can reuse (`modules/`) |
| **Component** | One module used inside a stack (`components.tfcomponent.hcl`) |
| **Deployment** | One copy of the stack, like `dev` or `prod` (`deployments.tfdeploy.hcl`) |
| **OIDC** | How Terraform Cloud logs in to AWS without saving any passwords or keys |

## Files

```
stack/
├── modules/                    the real code: vpc, rds, sg
├── components.tfcomponent.hcl  which modules to use and how they connect
├── providers.tfcomponent.hcl   how to connect to AWS
├── variables.tfcomponent.hcl   inputs each deployment must give
├── outputs.tfcomponent.hcl     values shown after a deployment
├── deployments.tfdeploy.hcl    the dev and prod deployments
└── bootstrap/                  one-time setup so Terraform Cloud can log in to AWS
```

## Before you start: change these to your own values

| File | Change |
|------|--------|
| `bootstrap/variables.tf` | `organization`: your Terraform Cloud org name |
| `../workspaces/variables.tf` | `organization`, `github_repo`, `github_app_installation_id` |
| `deployments.tfdeploy.hcl` | the account number in `role_arn`: your AWS account ID |

## Steps

Run every command from the main repo folder (`terraform-cloud-demo2`).

**1. Let Terraform Cloud log in to AWS** (one time, from your laptop):

```bash
cd stack/bootstrap
terraform init
terraform apply
cd ../..
```

**2. Create the project and the stack in Terraform Cloud:**

```bash
terraform login
cd workspaces
terraform init
terraform apply
cd ..
```

**3. Push your code to GitHub.** Terraform Cloud reads the `stack/` folder and plans
`dev` and `prod`.

**4. Approve the plans.** In Terraform Cloud, open **Projects → three-tier →
three-tier-stack**, then click each deployment and approve it.

## Clean up

**1. Delete the AWS resources.** In Terraform Cloud, open the stack and click
**New configuration**. Choose **Tear down Stack**, type `teardown`, then click **Start**.
Approve the destroy plans.

**2. Delete the stack and the AWS login setup** (only after step 1 finishes):

```bash
cd workspaces && terraform destroy && cd ..
cd stack/bootstrap && terraform destroy && cd ../..
```
