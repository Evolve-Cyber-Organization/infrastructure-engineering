# Terraform Stacks on HCP Terraform: Class Guide

Run **WordPress on AWS** in three environments (`dev`, `qa` and `prod`) with
**Terraform Stacks** on **HCP Terraform** (also called Terraform Cloud).

The app is split into **three stacks** that pass data to each other:

```
infrastructure  ──VPC──▶  database  ──DB address──▶  application
       └───────────────────VPC─────────────────────────────▲
```

---

## Course overview

| | |
|---|---|
| **Level** | Beginner. You have written basic Terraform before. |
| **Length** | About 4 hours (7 lessons), plus homework |
| **You will build** | A VPC, a MySQL database (RDS) and a WordPress web server, in `dev`, `qa` and `prod` |
| **Cost** | About **$0.10 per hour** for all three environments while they run. Clean up the same day. |

### What you will learn

By the end of this class you can:

1. Explain what a **stack**, **component** and **deployment** are
2. Let HCP Terraform log in to AWS **without saving any keys** (OIDC)
3. Create an HCP Terraform **project** and **stacks** with Terraform code
4. Deploy one stack to **three environments** and approve the plans
5. **Link stacks**, so one stack uses the outputs of another
6. Open a working **WordPress** site that you built with Terraform
7. Change the stacks, redeploy, and **tear everything down** safely

---

## Before class

### You should already know

- Basic Terraform: `init`, `plan`, `apply`, `destroy`
- What a variable, an output and a module are
- How to use git: `clone`, `commit`, `push`

### Accounts you need

| Account | Notes |
|---|---|
| **AWS** | Your own account. Your user needs admin rights (Lesson 1 creates an IAM role). |
| **GitHub** | Free account |
| **HCP Terraform** | Free account at [app.terraform.io](https://app.terraform.io). Create an **organization**. |

### Tools to install on your laptop

| Tool | Check it works |
|---|---|
| Terraform **1.13 or newer** (this class uses 1.15.2) | `terraform version` |
| AWS CLI | `aws --version` |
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

Your laptop needs a token so Terraform can create the project and stacks in Lesson 2.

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

The second command prints your 12-digit **account ID**. Write it down. You need it in
the next section.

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
| **Deployment** | One copy of a stack, like `dev`, `qa` or `prod` |
| **Linked stacks** | Stacks that share data. One stack **publishes** outputs, another stack **reads** them. |
| **OIDC** | A way for HCP Terraform to log in to AWS with a short-lived token instead of saved keys |
| **IAM role** | An AWS identity with permissions. HCP Terraform "becomes" this role during a run. |

---

## The big picture

```
 Your laptop                 HCP Terraform: project "wordpress"              AWS (each environment)
 ┌───────────────┐          ┌──────────────────────────────────────┐        ┌──────────────────────┐
 │ 1_aws_iam     │─apply───────────────────────────────────────────────────▶│ IAM role + OIDC trust│
 │ 2_stack       │─apply───▶│ 3 stacks, each with dev / qa / prod   │        │                      │
 │               │          │                                      │        │                      │
 │ git push      │─GitHub──▶│ infrastructure ──────────────────────┼──OIDC─▶│ VPC + subnets        │
 │ stack_config/ │          │      │ publishes VPC                  │        │                      │
 │ modules/      │          │      ▼                               │        │                      │
 └───────────────┘          │ database ────────────────────────────┼──OIDC─▶│ RDS MySQL            │
                            │      │ publishes DB address           │        │                      │
                            │      ▼                               │        │                      │
                            │ application ─────────────────────────┼──OIDC─▶│ EC2 web server (ASG) │
                            └──────────────────────────────────────┘        └──────────────────────┘
```

| Environment | Region | VPC CIDR |
|---|---|---|
| `dev` | us-east-1 | 10.10.0.0/16 |
| `qa` | us-east-2 | 10.20.0.0/16 |
| `prod` | us-west-2 | 10.30.0.0/16 |

---

## Folders

**Numbered folders: you run `terraform apply` in them, in this order.**

```
1_aws_iam/        Lesson 1: lets HCP Terraform log in to AWS
2_stack/          Lesson 2: creates the project and the 3 stacks in HCP Terraform
```

**Folders without a number: HCP Terraform runs them. You only edit and push.**

```
stack_config/
├── infrastructure/   Lesson 3: VPC and subnets
├── database/         Lesson 4: MySQL database
└── application/      Lesson 5: WordPress web server
modules/
├── vpc/              used by infrastructure
├── rds/              used by database
└── asg/              used by application
```

Every stack folder has the same five files:

| File | What it holds |
|---|---|
| `main.tfcomponent.hcl` | The **components**: which modules to use and how they connect |
| `provider.tfcomponent.hcl` | The AWS provider and how it logs in (OIDC) |
| `variables.tfcomponent.hcl` | Inputs every deployment must give |
| `output.tfcomponent.hcl` | Values the stack shows after a deployment |
| `deployments.tfdeploy.hcl` | The `dev`, `qa` and `prod` **deployments**, and links to other stacks |

Every module folder has the same files:

| File | What it holds |
|---|---|
| `terraform.tf` | Which providers the module needs |
| `data.tf` | Things the module **looks up**, like the latest AMI (only if it has any) |
| `main.tf` | The resources and registry modules |
| `variables.tf` | The module's inputs |
| `locals.tf` | Values the module works out from its inputs |
| `outputs.tf` | Values the module gives back |

> Only the file **ending** matters. Stacks read files that end in `.tfcomponent.hcl` and
> `.tfdeploy.hcl`. A file called `provider.hcl` is ignored, and the stack fails to validate.

### Change these to your own values first

| File | What to change |
|------|----------------|
| `1_aws_iam/variables.tf` | `organization`: your HCP Terraform organization name |
| `2_stack/variables.tf` | `organization`: same name. `github_repo`: `your-github-name/your-fork-name` |
| `stack_config/*/deployments.tfdeploy.hcl` (all 3) | The 12-digit number in `role_arn`: your AWS account ID |
| `stack_config/database/deployments.tfdeploy.hcl` and `stack_config/application/deployments.tfdeploy.hcl` | `Sadykov` in each `upstream_input` `source`: your organization name |

Commit and push these changes before Lesson 3.

> Run every command from the main repo folder. Each lab ends with `cd ..` to go back.

---

## Lesson 1: How HCP Terraform logs in to AWS (OIDC)

**Goal:** HCP Terraform can create things in AWS, and no AWS keys are stored anywhere.

### Concepts

HCP Terraform logs in to AWS with **OIDC**. It works like this:

1. For every run, HCP Terraform creates a short-lived **token**. The token says who is
   asking, for example: *organization Sadykov, project wordpress, stack database*.
2. AWS checks the token against a **trust policy** that lists the stacks allowed in.
3. If the check passes, AWS hands back temporary keys that last about 1 hour.

### Code walkthrough (`1_aws_iam/`)

| File | What it does |
|---|---|
| `terraform.tf` | Which providers this folder needs (`aws`, `tls`) |
| `provider.tf` | Uses your laptop's AWS login |
| `variables.tf` | Your organization, project, and the list of 3 stacks |
| `data.tf` | Builds the **trust policy** (only these 3 stacks may log in) and the extra permissions |
| `main.tf` | Creates the **OIDC provider** (AWS trusts `app.terraform.io`), the **role** `hcp-terraform-wordpress`, and its permissions |
| `output.tf` | Prints the role ARN |

### Lab 1

```bash
cd 1_aws_iam
terraform init
terraform apply
cd ..
```

**Check:** in the AWS console, open **IAM → Roles** and find `hcp-terraform-wordpress`.
Open its **Trust relationships** tab. You see one line for each stack.

> Ask: what would happen if a fourth stack tried to use this role?

---

## Lesson 2: Create the project and the stacks

**Goal:** HCP Terraform has a `wordpress` project with three empty stacks that watch your GitHub repo.

### Concepts

You can click through the HCP Terraform website to create a project and stacks. Here
we use Terraform itself, with the `tfe` provider. That way the setup is code, too.

### Code walkthrough (`2_stack/`)

| Code | What it does |
|---|---|
| `data "tfe_github_app_installation"` (`data.tf`) | Finds your GitHub connection by your GitHub username |
| `resource "tfe_project"` | Creates the `wordpress` project |
| `resource "tfe_stack"` with `for_each` | Creates the `infrastructure`, `database` and `application` stacks. Each one reads its own folder: `stack_config/<name>` |

### Lab 2

```bash
cd 2_stack
terraform init
terraform apply
cd ..
```

**Check:** in HCP Terraform, open **Projects → wordpress**. You see three stacks.
They say **no configurations** until you push in Lesson 3. That is expected.

---

## Lesson 3: The infrastructure stack (VPC)

**Goal:** a VPC exists in each of the three regions.

### Concepts: stack files vs normal Terraform

| Normal Terraform | Stack |
|---|---|
| `*.tf` files | `*.tfcomponent.hcl` and `*.tfdeploy.hcl` files |
| `module` blocks | `component` blocks |
| One state for each folder or workspace | One state for each **deployment** |
| `terraform plan` / `apply` on your laptop | HCP Terraform plans after you push to GitHub |

You never run `terraform apply` in a stack folder. `modules/` says **what** to build.
`stack_config/` says **which** modules, **where** (dev, qa, prod) and **how to log in**
to AWS. Modules cannot hold that, because they have no provider blocks.

### Code walkthrough (`stack_config/infrastructure/`)

1. **`main.tfcomponent.hcl`**: one component, `vpc`, from `modules/vpc`.
2. **`provider.tfcomponent.hcl`**: the AWS provider. It logs in with the OIDC token
   (`assume_role_with_web_identity`) and the role from Lesson 1.
3. **`variables.tfcomponent.hcl`**: inputs each deployment gives. `identity_token` is
   `ephemeral`, which means it is never saved in state.
4. **`deployments.tfdeploy.hcl`**: one `deployment` block for each environment, and a
   `publish_output` block that shares the VPC with other stacks:
   ```hcl
   publish_output "vpc" {
     value = {
       dev = {
         vpc_id          = deployment.dev.vpc_id
         private_subnets = deployment.dev.private_subnets
         ...
       }
       ...
     }
   }
   ```

### Lab 3

1. Check the stack code on your laptop:
   ```bash
   cd stack_config/infrastructure
   terraform stacks init
   terraform stacks validate
   cd ../..
   ```
2. Push your code to GitHub:
   ```bash
   git add .
   git commit -m "my values"
   git push
   ```
3. In HCP Terraform, open **Projects → wordpress → infrastructure**. Wait about a minute
   for the configuration to show **completed**. If nothing happens, click
   **Fetch configuration from VCS**.
4. Open the `dev` deployment, read the plan, and click **Approve**. Do the same for `qa`,
   then `prod`. This is how real teams work: check each environment before the next one.

**Check:** in the AWS console, open **VPC** in each region. You see `wordpress-dev` in
**us-east-1**, `wordpress-qa` in **us-east-2** and `wordpress-prod` in **us-west-2**.

---

## Lesson 4: Linked stacks: the database stack (RDS)

**Goal:** a MySQL database runs inside each VPC from Lesson 3.

### Concepts: linked stacks

The database must go in the VPC that the infrastructure stack built. Stacks share data
with two blocks, both in `deployments.tfdeploy.hcl`:

| Block | Where | What it does |
|---|---|---|
| `publish_output` | The stack that **gives** data (infrastructure) | Shares values with other stacks |
| `upstream_input` | The stack that **needs** data (database) | Reads another stack's published values |

```hcl
# stack_config/database/deployments.tfdeploy.hcl
upstream_input "infrastructure" {
  type   = "stack"
  source = "app.terraform.io/Sadykov/wordpress/infrastructure"   # organization/project/stack
}

deployment "dev" {
  inputs = {
    vpc_id          = upstream_input.infrastructure.vpc["dev"].vpc_id
    private_subnets = upstream_input.infrastructure.vpc["dev"].private_subnets
    ...
  }
}
```

When the infrastructure stack's outputs change, HCP Terraform **automatically** plans the
database stack again.

> Linked stacks must be in the **same project**.

### Code walkthrough (`stack_config/database/` and `modules/rds/`)

| Component | Source | What it builds |
|---|---|---|
| `db_sg` | Registry module `terraform-aws-modules/security-group/aws` | A firewall: MySQL (port 3306) only from inside the VPC |
| `rds` | `modules/rds` | A DB subnet group and a MySQL 8.0 database (`db.t4g.micro`) in the private subnets |

The database password is **never written in code**. RDS creates it and saves it in
**AWS Secrets Manager** (`manage_master_user_password = true`). The database stack then
publishes the database address and the secret's ARN for the application stack.

### Lab 4

1. In HCP Terraform, open **Projects → wordpress → database**.
2. Approve `dev`, then `qa`, then `prod`. Each database takes about **5 to 10 minutes**.

**Check:** in the AWS console, open **RDS → Databases** in each region. You see
`wordpress-dev`, `wordpress-qa` and `wordpress-prod`. In **Secrets Manager**, you see a
secret that starts with `rds!`.

> Ask: why can you not connect to the database from your laptop?

---

## Lesson 5: The application stack (WordPress web server)

**Goal:** open a working WordPress site in your browser.

### Concepts

The application stack reads from **two** upstream stacks:

- `infrastructure`: the VPC and the **public** subnets
- `database`: the database address and the password secret

### Code walkthrough (`stack_config/application/` and `modules/asg/`)

| Component | Source | What it builds |
|---|---|---|
| `web_sg` | Registry module `terraform-aws-modules/security-group/aws` | A firewall: HTTP (80) and HTTPS (443) from the internet |
| `asg` | `modules/asg`, which uses the registry module `terraform-aws-modules/autoscaling/aws` | An Auto Scaling group with **1** `t3.micro` web server |

Inside `modules/asg/`:

| File | What it does |
|---|---|
| `data.tf` | Looks up the **latest Amazon Linux 2023 AMI** in the region |
| `user_data.sh` | Boot script: installs Apache, PHP and WordPress, reads the password from Secrets Manager, and writes `wp-config.php` |
| `locals.tf` | Fills the database address into the boot script |
| `main.tf` | An IAM policy so the server can read **only** its own password secret, and the Auto Scaling group |

### Lab 5

1. In HCP Terraform, open **Projects → wordpress → application**.
2. Approve `dev`, then `qa`, then `prod`.
3. In the AWS console, open **EC2 → Instances** in **us-east-1**. Copy the **Public IPv4
   address** of `wordpress-dev`.
4. Wait about 3 minutes for the boot script, then open `http://<public-ip>` in your browser.

**Check:** you see the WordPress **install** page. Pick a site name, user and password.
You now have a WordPress site that Terraform built.

---

## Lesson 6: Change and redeploy

**Goal:** see how one code change rolls out to every environment.

### Lab 6: pick one or more

1. **Add a tag.** In `stack_config/infrastructure/provider.tfcomponent.hcl`, add
   `Owner = "your-name"` under `default_tags`. Push it. All three deployments plan a change.
2. **Watch a linked stack react.** Add an output to `modules/vpc/outputs.tf` and to the
   infrastructure stack's `publish_output`. Push it. After you approve, look at the
   database stack: HCP Terraform plans it again by itself.
3. **Make a bigger server.** In `modules/asg/variables.tf`, change `instance_type` to
   `t3.small`. Push it. Only the application stack changes.
4. **Break it on purpose.** Rename `stack_config/application/provider.tfcomponent.hcl` to
   `provider.hcl` and run `terraform stacks validate`. Read the error, then fix it.

> Ask: in Lab 6.3, why did the infrastructure and database stacks not change?

---

## Lesson 7: Clean up (always do this)

**Goal:** delete everything you built, so nothing is left in AWS or HCP Terraform.

You delete things in the **opposite order** you created them:

| Step | What you delete | Where | Created in |
|---|---|---|---|
| 1 | The application stack's resources | HCP Terraform website | Lesson 5 |
| 2 | The database stack's resources | HCP Terraform website | Lesson 4 |
| 3 | The infrastructure stack's resources | HCP Terraform website | Lesson 3 |
| 4 | The project and the 3 stacks | Your laptop, `2_stack/` | Lesson 2 |
| 5 | The IAM role and OIDC provider | Your laptop, `1_aws_iam/` | Lesson 1 |

> **Why this order?** The web server uses the database, and the database lives in the
> VPC. AWS cannot delete a VPC that still has a database in it. And HCP Terraform needs
> the IAM role to log in to AWS, so the role goes last.

### Steps 1 to 3: Tear down each stack (HCP Terraform website)

Do this for **application**, then **database**, then **infrastructure**:

1. Open **Projects → wordpress → `<stack name>`**.
2. Click **New configuration**.
3. In **Configuration type**, choose **Tear down Stack**.
4. Type `teardown` and click **Start**.
5. Open each deployment (`dev`, `qa`, `prod`) and **approve** its destroy plan.
6. Wait until every deployment shows **0 resources** before you start the next stack.

**Check:** in the AWS console, the EC2 instances, the RDS databases and the `wordpress-*`
VPCs are gone in all three regions.

### Step 4: Delete the project and stacks (your laptop)

```bash
cd 2_stack
terraform destroy
cd ..
```

Type `yes` when asked.

**Check:** in HCP Terraform, the `wordpress` project is gone.

### Step 5: Delete the IAM role and OIDC provider (your laptop)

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
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Organization, project or stack name does not match the trust policy | Names in `1_aws_iam/variables.tf` must match HCP Terraform exactly |
| Database or application stack cannot read `upstream_input` | The upstream stack has not been deployed yet, or the `source` has the wrong organization | Deploy infrastructure first, then database, then application. Check the `source` line. |
| `Reference to undeclared provider configuration` | A stack file has the wrong ending, like `provider.hcl` | Rename it to end in `.tfcomponent.hcl` |
| WordPress page does not load | The boot script is still running, or you used `https://` | Wait 3 minutes. Use `http://<public-ip>`. |
| WordPress says `Error establishing a database connection` | The database is not ready yet | Wait until the database stack shows **applied**, then in **EC2 → Auto Scaling groups**, terminate the instance. A new one starts with the right settings. |
| Lesson 1: `EntityAlreadyExists` for the OIDC provider | Your AWS account already has an HCP Terraform OIDC provider (only one is allowed for each account) | Import it: `terraform import aws_iam_openid_connect_provider.hcp arn:aws:iam::<account-id>:oidc-provider/app.terraform.io`, then run `terraform apply` again |
| Lesson 2: name already taken | Your organization already has a `wordpress` project or a stack with the same name | Delete the old one, or change the names in `2_stack/variables.tf` and `1_aws_iam/variables.tf` |
| `terraform login` says the token is invalid | You copied part of the token, or it was deleted | Run `terraform login` again and paste a new token |
| Plan waits a long time | The Free plan runs 1 operation at a time | Wait. Deployments take turns. |

---

## Cost and limits

**AWS cost while everything runs** (all three environments, approximate):

| Item | Count | About |
|---|---|---|
| RDS `db.t4g.micro` | 3 | $0.05 per hour |
| EC2 `t3.micro` | 3 | $0.03 per hour |
| Public IPv4 addresses | 3 | $0.015 per hour |
| Secrets Manager secrets | 3 | $1.20 per month |

That is about **$0.10 per hour**. New AWS accounts may get some of this free. The VPC has
no NAT gateway, so it costs nothing. **Clean up the same day** (Lesson 7).

**HCP Terraform Free plan:**

- 500 managed resources across all workspaces and stacks. This class uses well under that.
- 1 run at a time
- Auto-approve rules for deployments need a paid plan, so this class approves by hand.

---

## Homework

1. Draw the big picture from memory. Label each arrow.
2. Answer in one sentence each:
   - How does HCP Terraform log in to AWS?
   - What is the difference between a component and a deployment?
   - Why do the modules have no `provider` block?
   - What do `publish_output` and `upstream_input` do?
   - Where is the database password stored, and who can read it?
3. **Stretch:** add a load balancer to the application stack, so the site has one address
   that does not change when the server is replaced.

## Further reading

- [Terraform Stacks overview](https://developer.hashicorp.com/terraform/language/stacks)
- [Authenticate a stack to AWS (OIDC)](https://developer.hashicorp.com/terraform/language/stacks/deploy/authenticate)
- [Pass data between stacks (linked stacks)](https://developer.hashicorp.com/terraform/language/stacks/deploy/pass-data)
- [Deployment block reference](https://developer.hashicorp.com/terraform/language/block/stack/tfdeploy/deployment)
- [Destroy a stack](https://developer.hashicorp.com/terraform/cloud-docs/stacks/destroy)
- [Tutorial: deploy a stack](https://developer.hashicorp.com/terraform/tutorials/cloud/stacks-deploy)
