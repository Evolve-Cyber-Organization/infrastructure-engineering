# Terraform Stacks on HCP Terraform: Class Guide

Build the same AWS network in three environments (`dev`, `qa` and `prod`) from one copy of
code, using **Terraform Stacks** on **HCP Terraform** (also called Terraform Cloud).

---

## Course overview

| | |
|---|---|
| **Level** | Beginner. You have written basic Terraform before. |
| **Length** | About 3 hours (5 lessons), plus homework |
| **You will build** | A VPC, a DB subnet group and a security group, in `dev`, `qa` and `prod` |
| **Cost** | $0 if you clean up. No NAT gateway and no servers are created. |

### What you will learn

By the end of this class you can:

1. Explain what a **stack**, **component** and **deployment** are
2. Let HCP Terraform log in to AWS **without saving any keys** (OIDC)
3. Create an HCP Terraform **project** and **stack** with Terraform code
4. Deploy one stack to **three environments** and approve the plans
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

1. **Fork** this repo to your own GitHub account, then clone your fork:
   ```bash
   git clone https://github.com/<your-github-name>/terraform-cloud-demo2.git
   cd terraform-cloud-demo2
   ```
2. **Connect GitHub to HCP Terraform.** Open **Organization Settings → Version Control →
   Providers**, click **Add a VCS provider**, and choose **GitHub → GitHub App**. When
   GitHub asks, allow it to see your fork.
3. **Log in to HCP Terraform** from your laptop (see below).
4. **Log in to AWS** from your laptop (see below).

### Log in to HCP Terraform (`terraform login`)

Your laptop needs a token so Terraform can create the project and the stack in Lesson 2.

1. Run:
   ```bash
   terraform login
   ```
2. Terraform asks: `Do you want to proceed?` Type `yes`.
3. Your browser opens the HCP Terraform **Tokens** page. Sign in if asked.
4. Give the token a description, such as `my laptop`, and click **Generate token**.
5. Copy the token and paste it into the terminal. You will not see it as you paste. Press **Enter**.
6. You see `Welcome to HCP Terraform!`. You are logged in.

Terraform saves the token here:

| Laptop | File |
|---|---|
| Mac / Linux | `~/.terraform.d/credentials.tfrc.json` |
| Windows | `%APPDATA%\terraform.d\credentials.tfrc.json` |

> Treat this token like a password. Never put it in a `.tf` file or push it to GitHub.
> To log out, run `terraform logout`.

### Log in to AWS (`aws configure`)

Lesson 1 runs from your laptop and creates an IAM role, so your laptop needs AWS access.

```bash
aws configure        # paste your access key, secret key, and region us-east-1
aws sts get-caller-identity
```

The second command prints your 12-digit **account ID**. Write it down: you need it in
`stack_config/deployments.tfdeploy.hcl`.

> If your company uses AWS SSO, run `aws configure sso` and then `aws sso login` instead.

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
| **Deployment** | One copy of the stack, like `dev`, `qa` or `prod` |
| **OIDC** | A way for HCP Terraform to log in to AWS with a short-lived token instead of saved keys |
| **IAM role** | An AWS identity with permissions. HCP Terraform "becomes" this role during a run. |

---

## The big picture

```
        Your laptop                         HCP Terraform                     AWS
 ┌──────────────────────┐            ┌──────────────────────┐      ┌──────────────────────┐
 │ 1_aws_iam  ──apply───┼────────────┼──────────────────────┼─────▶│ IAM role + OIDC trust│
 │ 2_stack    ──apply───┼───────────▶│ project "wordpress"  │      │                      │
 │                      │            │ stack "wordpress"    │      │                      │
 │ git push ────────────┼──GitHub───▶│   ├─ deployment dev  │─────▶│ dev  (us-east-1)     │
 │ stack_config         │            │   ├─ deployment qa   │ OIDC │ qa   (us-east-2)     │
 │ modules              │            │   └─ deployment prod │      │ prod (us-west-2)     │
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
├── main.tfcomponent.hcl         which modules to use and how they connect
├── provider.tfcomponent.hcl     how to connect to AWS
├── variables.tfcomponent.hcl    inputs each deployment must give
├── output.tfcomponent.hcl       values shown after a deployment
└── deployments.tfdeploy.hcl     the dev, qa and prod deployments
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

HCP Terraform logs in to AWS with **OIDC**. It works like this:

1. For every run, HCP Terraform creates a short-lived **token**. The token says who is
   asking, for example: *organization Sadykov, project wordpress, stack wordpress*.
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

**Check:** in the AWS console, open **IAM → Roles** and find `hcp-terraform-wordpress`.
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
| `resource "tfe_project"` | Creates the `wordpress` project |
| `resource "tfe_stack"` | Creates the `wordpress` stack and points it at the `stack_config` folder of your repo |

### Lab 2

```bash
cd 2_stack
terraform init
terraform apply
cd ..
```

**Check:** in HCP Terraform, open **Projects → wordpress**. You see the `wordpress` stack.
It says **no configurations** yet. That is expected: it has not read your code yet.

---

## Lesson 3: Inside a stack, then deploy it

**Goal:** `dev`, `qa` and `prod` are all built in AWS.

### Concepts: stack files vs normal Terraform

| Normal Terraform | Stack |
|---|---|
| `*.tf` files | `*.tfcomponent.hcl` and `*.tfdeploy.hcl` files. Only the ending matters, so we name them like normal Terraform: `main`, `provider`, `variables`, `output`. |
| `module` blocks | `component` blocks |
| One state for each folder or workspace | One state for each **deployment** |
| Pass data with `terraform_remote_state` | Components pass data directly: `component.vpc.vpc_id` |
| `terraform plan` / `apply` on your laptop | HCP Terraform plans after you push to GitHub |

### Code walkthrough (`stack_config/`)

You never run `terraform apply` in this folder. HCP Terraform reads it on every push.
`modules/` says **what** to build. `stack_config/` says **which** modules, **where**
(dev, qa, prod) and **how to log in** to AWS. Modules cannot hold that, because they have
no provider blocks.

1. **`main.tfcomponent.hcl`**: three components. `rds` and `sg` use outputs from `vpc`:
   ```hcl
   component "rds" {
     source = "../modules/rds"
     inputs = {
       subnet_ids = component.vpc.private_subnets   # output of the vpc component
     }
   }
   ```
2. **`provider.tfcomponent.hcl`**: the AWS provider. It logs in with the OIDC token
   (`assume_role_with_web_identity`) and the role from Lesson 1.
3. **`variables.tfcomponent.hcl`**: inputs every deployment must give. `identity_token`
   is `ephemeral`, which means it is never saved in state.
4. **`deployments.tfdeploy.hcl`**: the `identity_token` block, plus one `deployment`
   block for each environment:

   | Deployment | Region | VPC CIDR |
   |---|---|---|
   | `dev` | us-east-1 | 10.10.0.0/16 |
   | `qa` | us-east-2 | 10.20.0.0/16 |
   | `prod` | us-west-2 | 10.30.0.0/16 |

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
4. Open the `dev` deployment, read the plan, and click **Approve**. Do the same for `qa`,
   then `prod`. This is how real teams work: check each environment before the next one.

**Check:** in the AWS console, open **VPC** in each region. You see `wordpress-dev` in
**us-east-1**, `wordpress-qa` in **us-east-2** and `wordpress-prod` in **us-west-2**.

---

## Lesson 4: Change and redeploy

**Goal:** see how one code change rolls out to every deployment.

### Lab 4: pick one or more

1. **Add a tag.** In `stack_config/provider.tfcomponent.hcl`, add `Owner = "your-name"`
   under `default_tags`. Push it. Both deployments plan a change. Approve them.
2. **Add a `staging` deployment.** Copy the `qa` block in `deployments.tfdeploy.hcl`,
   rename it to `staging`, and use region `us-west-1` and CIDR `10.40.0.0/16`. Push it.
3. **Add an output.** Add `public_subnets` to `output.tfcomponent.hcl`. Hint: the `vpc`
   module already outputs it.

> Ask: in Lab 4.2, why did you not need to touch the IAM role or the modules?

---

## Lesson 5: Clean up (always do this)

**Goal:** delete everything you built, so nothing is left in AWS or HCP Terraform.

You delete things in the **opposite order** you created them:

| Step | What you delete | Where | Created in |
|---|---|---|---|
| 1 | The AWS resources of `dev`, `qa` and `prod` | HCP Terraform website | Lesson 3 |
| 2 | The `wordpress` stack and `wordpress` project | Your laptop, `2_stack/` | Lesson 2 |
| 3 | The IAM role and OIDC provider | Your laptop, `1_aws_iam/` | Lesson 1 |

> **Why this order?** HCP Terraform uses the IAM role to log in to AWS. If you delete the
> role first, HCP Terraform cannot log in anymore, and your VPCs stay in AWS.

### Step 1: Delete the AWS resources (HCP Terraform website)

1. Open **Projects → wordpress → wordpress**.
2. Click **New configuration**.
3. In **Configuration type**, choose **Tear down Stack**.
4. Type `teardown` and click **Start**.
5. Open each deployment (`dev`, `qa`, `prod`) and **approve** its destroy plan.

**Check:** every deployment shows **0 resources**. In the AWS console, the `wordpress-dev`,
`wordpress-qa` and `wordpress-prod` VPCs are gone.

> Do not go to Step 2 until all three deployments are empty.

### Step 2: Delete the stack and project (your laptop)

```bash
cd 2_stack
terraform destroy
cd ..
```

Type `yes` when asked.

**Check:** in HCP Terraform, the `wordpress` project is gone.

### Step 3: Delete the IAM role and OIDC provider (your laptop)

```bash
cd 1_aws_iam
terraform destroy
cd ..
```

Type `yes` when asked.

**Check:** in the AWS console, **IAM → Roles** no longer lists `hcp-terraform-wordpress`.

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
| Lesson 1: `EntityAlreadyExists` for the OIDC provider | Your AWS account already has an HCP Terraform OIDC provider (only one is allowed for each account) | Import it: `terraform import aws_iam_openid_connect_provider.hcp arn:aws:iam::<account-id>:oidc-provider/app.terraform.io`, then run `terraform apply` again |
| Lesson 2: name already taken | Your HCP Terraform organization already has a `wordpress` project or a `wordpress` stack | Delete the old one, or change `project_name` in `2_stack/variables.tf` and `project` in `1_aws_iam/variables.tf` |
| `terraform login` says the token is invalid | You copied part of the token, or it was deleted | Run `terraform login` again and paste a new token |
| Plan waits a long time | The Free plan runs 1 operation at a time | Wait. `dev`, `qa` and `prod` take turns. |

---

## Limits on the HCP Terraform Free plan

- 500 managed resources across all workspaces and stacks. This lab uses about 30 for each deployment (about 90 in total).
- 1 run at a time
- Auto-approve rules for deployments need a paid plan, so this class approves by hand.

---

## Homework

1. Draw the big picture from memory and label each arrow.
2. Answer in one sentence each:
   - How does HCP Terraform log in to AWS?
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
