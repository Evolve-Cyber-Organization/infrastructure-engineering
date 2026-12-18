# Terraform Stacks on HCP Terraform: Class Guide

Build the same AWS network in two environments (`dev` and `prod`) from one copy of
code, using **Terraform Stacks** on **HCP Terraform** (also called Terraform Cloud).

---

## Course overview

| | |
|---|---|
| **Level** | Beginner. You have written basic Terraform before. |
| **Length** | About 3 hours (5 lessons), plus homework |
| **You will build** | A VPC, a DB subnet group and a security group, in `dev` and `prod` |
| **Cost** | $0 if you clean up. No NAT gateway and no servers are created. |

### What you will learn

By the end of this class you can:

1. Explain what a **stack**, **component** and **deployment** are
2. Let HCP Terraform log in to AWS **without saving any keys** (OIDC)
3. Create an HCP Terraform **project** and **stack** with Terraform code
4. Deploy one stack to **two environments** and approve the plans
5. Change the stack, redeploy it, and **tear it down** safely

---

## Before class

### You should already know

- Basic Terraform: `init`, `plan`, `apply`, `destroy`
- What a variable, an output and a module are
- How to use git: `clone`, `commit`, `push`

### Accounts you need

| Account | Notes |
|---|---|
| **AWS** | Your own account. Your user needs IAM admin rights (Lesson 1 creates an IAM role). |
| **GitHub** | Free account |
| **HCP Terraform** | Free account at [app.terraform.io](https://app.terraform.io). Create an **organization**. |

### Tools to install on your laptop

| Tool | Check it works |
|---|---|
| Terraform **1.13 or newer** (this class uses 1.15.2) | `terraform version` |
| AWS CLI, logged in to your account | `aws sts get-caller-identity` |
| git | `git --version` |
| VS Code (recommended) | |

### Set up before Lesson 1

1. **Fork** this repo to your own GitHub account, then clone your fork.
2. In HCP Terraform, open **Organization Settings → Version Control → Providers** and
   connect **GitHub (GitHub App)**. Allow it to see your fork.
3. Run `terraform login` and follow the steps.

---

## Words to know

| Word | Meaning |
|------|---------|
| **HCP Terraform** | HashiCorp's website that runs Terraform for you (old name: Terraform Cloud) |
| **Organization** | Your account space in HCP Terraform |
| **Project** | A folder in HCP Terraform that groups stacks and workspaces |
| **Module** | A folder of Terraform code you can reuse (`modules/`) |
| **Stack** | A group of modules that HCP Terraform deploys together |
| **Component** | One module used inside a stack |
| **Deployment** | One copy of the stack, like `dev` or `prod` |
| **OIDC** | A way for HCP Terraform to log in to AWS with a short-lived token instead of saved keys |
| **IAM role** | An AWS identity with permissions. HCP Terraform "becomes" this role during a run. |

---

## The big picture

```
        Your laptop                         HCP Terraform                     AWS
 ┌──────────────────────┐            ┌──────────────────────┐      ┌──────────────────────┐
 │ 1_aws_iam  ──apply───┼────────────┼──────────────────────┼─────▶│ IAM role + OIDC trust│
 │ 2_stack    ──apply───┼───────────▶│ project "three-tier" │      │                      │
 │                      │            │ stack  "three-tier-  │      │                      │
 │ git push ────────────┼──GitHub───▶│        stack"        │─────▶│ dev  (us-east-1)     │
 │ stack_config         │            │   ├─ deployment dev  │ OIDC │ prod (us-east-2)     │
 │ modules              │            │   └─ deployment prod │      │  VPC, subnets, SG... │
 └──────────────────────┘            └──────────────────────┘      └──────────────────────┘
```

## Folders

**Numbered folders: you run `terraform apply` in them, in this order.**

```
1_aws_iam/      Lesson 1: lets HCP Terraform log in to AWS
2_stack/        Lesson 2: creates the project and the stack in HCP Terraform
```

**Folders without a number: HCP Terraform runs them. You only edit and push.**

```
stack_config/   Lesson 3: the stack config HCP Terraform reads on every push
├── components.tfcomponent.hcl    which modules to use and how they connect
├── providers.tfcomponent.hcl     how to connect to AWS
├── variables.tfcomponent.hcl     inputs each deployment must give
├── outputs.tfcomponent.hcl       values shown after a deployment
└── deployments.tfdeploy.hcl      the dev and prod deployments
modules/        the real code: vpc, rds, sg (used by stack_config)
```

### Change these to your own values first

| File | What to change |
|------|----------------|
| `1_aws_iam/variables.tf` | `organization`: your HCP Terraform organization name |
| `2_stack/variables.tf` | `organization`: same name. `github_repo`: `your-github-name/your-fork-name` |
| `stack_config/deployments.tfdeploy.hcl` | the 12-digit number in `role_arn`: your AWS account ID |

Commit and push these changes before Lesson 3.

> Run every command from the main repo folder. Each lab ends with `cd ..` to go back.

---

## Lesson 1: How HCP Terraform logs in to AWS (OIDC)

**Goal:** HCP Terraform can create things in AWS, and no AWS keys are stored anywhere.

### Concepts

The old way saves `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` in HCP Terraform.
Those keys never expire, and anyone who gets them can use your account.

The OIDC way works like this:

1. For every run, HCP Terraform creates a short-lived **token**. The token says who is
   asking, for example: *organization Sadykov, project three-tier, stack three-tier-stack*.
2. AWS checks the token against a **trust policy** that says which stack is allowed in.
3. If the check passes, AWS hands back temporary keys that last about 1 hour.

### Code walkthrough (`1_aws_iam/`)

| File | What it does |
|---|---|
| `provider.tf` | Uses your laptop's AWS login |
| `variables.tf` | Your organization, project and stack names |
| `data.tf` | Builds the **trust policy**: only this one stack may use the role |
| `main.tf` | Creates the **OIDC provider** (AWS trusts `app.terraform.io`), the **role**, and its permissions |
| `output.tf` | Prints the role ARN |

### Lab 1

```bash
cd 1_aws_iam
terraform init
terraform apply
cd ..
```

**Check:** in the AWS console, open **IAM → Roles** and find `hcp-terraform-three-tier-stack`.
Open its **Trust relationships** tab and read the condition.

> Ask: what would happen if someone else's stack tried to use this role?

---

## Lesson 2: Create the project and the stack

**Goal:** HCP Terraform has an empty stack that watches your GitHub repo.

### Concepts

You can click through the HCP Terraform website to create a project and a stack. Here
we use Terraform itself, with the `tfe` provider. That way the setup is code, too.

### Code walkthrough (`2_stack/`)

| Code | What it does |
|---|---|
| `data "tfe_github_app_installation"` | Finds your GitHub connection by your GitHub username |
| `resource "tfe_project"` | Creates the `three-tier` project |
| `resource "tfe_stack"` | Creates `three-tier-stack` and points it at the `stack_config` folder of your repo |

### Lab 2

```bash
cd 2_stack
terraform init
terraform apply
cd ..
```

**Check:** in HCP Terraform, open **Projects → three-tier**. You see `three-tier-stack`.
It says **no configurations** yet. That is expected: it has not read your code yet.

---

## Lesson 3: Inside a stack, then deploy it

**Goal:** `dev` and `prod` are both built in AWS.

### Concepts: stack files vs normal Terraform

| Normal Terraform | Stack |
|---|---|
| `*.tf` files | `*.tfcomponent.hcl` and `*.tfdeploy.hcl` files |
| `module` blocks | `component` blocks |
| One state for each folder or workspace | One state for each **deployment** |
| Pass data with `terraform_remote_state` | Components pass data directly: `component.vpc.vpc_id` |
| `terraform plan` / `apply` on your laptop | HCP Terraform plans after you push to GitHub |

### Code walkthrough (`stack_config/`)

You never run `terraform apply` in this folder. HCP Terraform reads it on every push.
`modules/` says **what** to build. `stack_config/` says **which** modules, **where**
(dev, prod) and **how to log in** to AWS. Modules cannot hold that, because they have
no provider blocks.

1. **`components.tfcomponent.hcl`**: three components. `rds` and `sg` use outputs from `vpc`:
   ```hcl
   component "rds" {
     source = "../modules/rds"
     inputs = {
       subnet_ids = component.vpc.private_subnets   # output of the vpc component
     }
   }
   ```
2. **`providers.tfcomponent.hcl`**: the AWS provider. It logs in with the OIDC token
   (`assume_role_with_web_identity`) and the role from Lesson 1.
3. **`variables.tfcomponent.hcl`**: inputs every deployment must give. `identity_token`
   is `ephemeral`, which means it is never saved in state.
4. **`deployments.tfdeploy.hcl`**: the `identity_token` block, plus one `deployment`
   block for each environment:

   | Deployment | Region | VPC CIDR |
   |---|---|---|
   | `dev` | us-east-1 | 10.10.0.0/16 |
   | `prod` | us-east-2 | 10.20.0.0/16 |

5. **`modules/`**: normal Terraform code. These modules have **no `provider` blocks**.
   Stacks pass the provider in.

### Lab 3

1. Check the stack code on your laptop:
   ```bash
   cd stack_config
   terraform stacks init
   terraform stacks validate
   cd ..
   ```
2. Push your code to GitHub:
   ```bash
   git add .
   git commit -m "my values"
   git push
   ```
3. In HCP Terraform, open the stack. Wait about a minute for the configuration to
   show **completed**. If nothing happens, click **Fetch configuration from VCS**.
4. Open the `dev` deployment, read the plan, and click **Approve**. Do the same for `prod`.

**Check:** in the AWS console, open **VPC** in **us-east-1**, then in **us-east-2**.
You see `stack-dev` in one region and `stack-prod` in the other.

---

## Lesson 4: Change and redeploy

**Goal:** see how one code change rolls out to every deployment.

### Lab 4: pick one or more

1. **Add a tag.** In `stack_config/providers.tfcomponent.hcl`, add `Owner = "your-name"`
   under `default_tags`. Push it. Both deployments plan a change. Approve them.
2. **Add a `staging` deployment.** Copy the `dev` block in `deployments.tfdeploy.hcl`,
   rename it to `staging`, and use region `us-west-2` and CIDR `10.30.0.0/16`. Push it.
3. **Add an output.** Add `public_subnets` to `outputs.tfcomponent.hcl`. Hint: the `vpc`
   module already outputs it.

> Ask: in Lab 4.2, why did you not need to touch the IAM role or the modules?

---

## Lesson 5: Clean up (always do this)

Delete things in **reverse order: 3, then 2, then 1**.

1. **3: delete the AWS resources.** In HCP Terraform, open the stack and click
   **New configuration**. Choose **Tear down Stack**, type `teardown`, then click
   **Start**. Approve the destroy plans.
2. **2 and 1: delete the stack, then the AWS login setup.** Wait until step 1 finishes.
   ```bash
   cd 2_stack && terraform destroy && cd ..
   cd 1_aws_iam && terraform destroy && cd ..
   ```

> Why this order? If you delete the IAM role first, HCP Terraform can no longer log in
> to AWS to delete your VPCs.

---

## Stacks vs workspaces

| Use **workspaces** when... | Use **stacks** when... |
|---|---|
| One configuration manages everything | Infrastructure is split into parts that pass data to each other |
| Environments must be strictly separate (compliance, blast radius) | The same infrastructure repeats across environments, regions or accounts |
| A CI/CD pipeline or branch-per-environment controls promotion | You want every environment rolled out from one place |

Features **only workspaces** have today: policy as code (Sentinel/OPA), run triggers,
drift detection, run tasks.

Features **only stacks** have: deployments, deferred changes, linked stacks
(`publish_output` / `upstream_input`).

Source: [Compare Stacks and workspaces](https://developer.hashicorp.com/terraform/cloud-docs/stack-workspace)

---

## Troubleshooting

| Error or symptom | Cause | Fix |
|---|---|---|
| `OAuth token does not exist` | Wrong VCS connection ID | This repo uses the GitHub App. Make sure it is connected (see "Before class"). |
| `Repository doesn't exist or isn't accessible` | The GitHub App cannot see your repo | GitHub → **Settings → Applications → Terraform Cloud → Configure**. Add your fork. |
| `2_stack` apply fails on `tfe_github_app_installation` | `github_repo` owner is wrong, or the GitHub App is not installed on that account | Check `github_repo` in `2_stack/variables.tf` |
| Stack shows **no configurations found** | Nothing pushed since the stack was created | Push a commit, or click **Fetch configuration from VCS** |
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Org, project or stack name does not match the trust policy | Names in `1_aws_iam/variables.tf` must match HCP Terraform exactly |
| Plan waits a long time | The Free plan runs 1 operation at a time | Wait. `dev` and `prod` take turns. |

---

## Limits on the HCP Terraform Free plan

- 500 managed resources across all workspaces and stacks. This lab uses about 30 for each deployment.
- 1 run at a time
- Auto-approve rules for deployments need a paid plan, so this class approves by hand.

---

## Homework

1. Draw the big picture from memory and label each arrow.
2. Answer in one sentence each:
   - Why are there no AWS keys in HCP Terraform?
   - What is the difference between a component and a deployment?
   - Why do the modules have no `provider` block?
3. **Stretch:** read about [linked stacks](https://developer.hashicorp.com/terraform/language/stacks/deploy/pass-data).
   Plan how you would split this into a `network` stack and an `app` stack.

## Further reading

- [Terraform Stacks overview](https://developer.hashicorp.com/terraform/language/stacks)
- [Authenticate a stack to AWS (OIDC)](https://developer.hashicorp.com/terraform/language/stacks/deploy/authenticate)
- [Deployment block reference](https://developer.hashicorp.com/terraform/language/block/stack/tfdeploy/deployment)
- [Destroy a stack](https://developer.hashicorp.com/terraform/cloud-docs/stacks/destroy)
- [Tutorial: deploy a stack](https://developer.hashicorp.com/terraform/tutorials/cloud/stacks-deploy)
