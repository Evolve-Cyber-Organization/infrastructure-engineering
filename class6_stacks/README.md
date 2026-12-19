# Class 6: Terraform Stacks

**Goal:** WordPress runs in **three environments** (`dev`, `qa`, `prod`), built by three
linked **stacks** that use your modules from class 1.

| | |
|---|---|
| **Length** | About 3 hours (7 lessons) |
| **AWS cost** | About **$0.10 per hour** for all three environments. Clean up the same day. |
| **Before this class** | Classes 1 and 3 (class 4 helps you compare) |

The app is split into three stacks that pass data to each other:

```
infrastructure  ──VPC──▶  database  ──DB address──▶  application
       └───────────────────VPC─────────────────────────────▲
```

---

## What you will learn

1. What a **stack**, **component** and **deployment** are
2. How a stack logs in to AWS with an **identity token** (OIDC)
3. Deploy one stack to **three environments** and approve each one
4. **Link stacks**, so one stack uses the outputs of another
5. Read a **variable set** from a stack (`store "varset"`)
6. Change the stacks, redeploy, and **tear everything down** safely

---

## Words to know

| Word | Meaning |
|------|---------|
| **Stack** | A group of components that HCP Terraform deploys together |
| **Component** | One module used inside a stack. Like a `module` block. |
| **Deployment** | One copy of a stack, like `dev`, `qa` or `prod`. Each has its own state. |
| **Linked stacks** | Stacks that share data. One stack **publishes** outputs, another stack **reads** them. |
| **Identity token** | The short-lived OIDC token a deployment uses to log in to AWS |

---

## The big picture

```
 Your laptop                 HCP Terraform: project "wordpress"              AWS (each environment)
 ┌───────────────┐          ┌──────────────────────────────────────┐        ┌──────────────────────┐
 │ 1_aws_iam     │─apply───────────────────────────────────────────────────▶│ IAM role for stacks  │
 │ 2_stack       │─apply───▶│ 3 stacks, each with dev / qa / prod   │        │                      │
 │               │          │                                      │        │                      │
 │ git push      │─GitHub──▶│ infrastructure ──────────────────────┼──OIDC─▶│ VPC + subnets        │
 │ stack_config/ │          │      │ publishes VPC                  │        │                      │
 └───────────────┘          │      ▼                               │        │                      │
                            │ database ────────────────────────────┼──OIDC─▶│ RDS MySQL            │
       Private registry     │      │ publishes DB address           │        │                      │
       (class 1 modules) ──▶│      ▼                               │        │                      │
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

```
class6_stacks/
├── 1_aws_iam/          your laptop: IAM role for the 3 stacks
├── 2_stack/            your laptop: the "wordpress" project and the 3 stacks
└── stack_config/       HCP Terraform reads these. You only edit and push.
    ├── infrastructure/     Lesson 3: VPC (your vpc module)
    ├── database/           Lesson 4: MySQL (your rds module)
    └── application/        Lesson 5: web server (your asg module)
```

Every stack folder has the same five files:

| File | What it holds |
|---|---|
| `main.tfcomponent.hcl` | The **components**: which modules to use and how they connect |
| `provider.tfcomponent.hcl` | The AWS provider and how it logs in (OIDC) |
| `variables.tfcomponent.hcl` | Inputs every deployment must give |
| `output.tfcomponent.hcl` | Values the stack shows after a deployment |
| `deployments.tfdeploy.hcl` | The `dev`, `qa` and `prod` **deployments**, and links to other stacks |

> Only the file **ending** matters. Stacks read files that end in `.tfcomponent.hcl` and
> `.tfdeploy.hcl`. A file called `provider.hcl` is ignored, and the stack fails to validate.

The modules are **not** in this folder. The components use your published modules:
`source = "app.terraform.io/Sadykov/vpc/aws"`.

---

## Lesson 1: The IAM role for stacks

**Goal:** the three stacks can log in to AWS.

### Concepts

Class 3 created the **OIDC provider** (AWS trusts `app.terraform.io`). Only one is
allowed per AWS account, so class 6 **reuses** it and only adds a new **role** for stacks.

A stack's token looks different from a workspace's token:

| Who | Token subject |
|---|---|
| Workspace (class 4) | `organization:Sadykov:project:workspaces:workspace:database-dev:run_phase:apply` |
| Stack (class 6) | `organization:Sadykov:project:wordpress:stack:database:...` |

### Code walkthrough (`1_aws_iam/`)

| File | What it does |
|---|---|
| `data.tf` | **Looks up** the OIDC provider from class 3, builds the **trust policy** (only these 3 stacks), and the extra permissions |
| `main.tf` | Creates the role `hcp-terraform-wordpress` and its permissions |
| `variables.tf` | Your organization, the project `wordpress`, and the list of 3 stacks |

### Lab 1

```bash
cd class6_stacks/1_aws_iam
terraform init
terraform apply
cd ../..
```

**Check:** in the AWS console, open **IAM → Roles → hcp-terraform-wordpress → Trust
relationships**. You see one line for each stack.

---

## Lesson 2: Create the project and the stacks

**Goal:** HCP Terraform has a `wordpress` project with three stacks that watch your repo.

### Code walkthrough (`2_stack/`)

| Code | What it does |
|---|---|
| `resource "tfe_project"` | Creates the `wordpress` project |
| `resource "tfe_stack"` with `for_each` | Creates `infrastructure`, `database` and `application`. Each reads `class6_stacks/stack_config/<name>`. |
| `resource "tfe_project_variable_set"` | Lets the stacks read the `ssh` variable set from class 3 |

### Lab 2

```bash
cd class6_stacks/2_stack
terraform init
terraform apply
cd ../..
```

**Check:** in HCP Terraform, open **Projects → wordpress**. You see three stacks.

---

## Lesson 3: The infrastructure stack (VPC)

**Goal:** a VPC exists in each of the three regions.

### Concepts: stack files vs workspaces

| Workspaces (class 4) | Stacks |
|---|---|
| `*.tf` files | `*.tfcomponent.hcl` and `*.tfdeploy.hcl` files |
| `module` blocks | `component` blocks |
| One workspace for each layer **and** each environment (3 × 3 = 9) | One stack for each layer, with 3 **deployments** (3 stacks) |
| AWS login from a variable set | AWS login from an `identity_token` block |
| `terraform_remote_state` + run triggers | `publish_output` + `upstream_input` |

### Code walkthrough (`stack_config/infrastructure/`)

1. **`main.tfcomponent.hcl`**: one component, `vpc`, from your private registry.
2. **`provider.tfcomponent.hcl`**: the AWS provider. It logs in with the identity token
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
   cd class6_stacks/stack_config/infrastructure
   terraform stacks init
   terraform stacks validate
   cd ../../..
   ```
2. Push your code to GitHub (`git push`).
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
database stack again. Linked stacks must be in the **same project**.

### Code walkthrough (`stack_config/database/`)

| Component | Source | What it builds |
|---|---|---|
| `db_sg` | Public registry `terraform-aws-modules/security-group/aws` | A firewall: MySQL (3306) only from inside the VPC |
| `rds` | Your private registry `app.terraform.io/Sadykov/rds/aws` | A DB subnet group and a MySQL 8.0 database |

The database stack publishes the database address and the password secret's ARN for the
application stack.

### Lab 4

1. Open **Projects → wordpress → database**.
2. Approve `dev`, then `qa`, then `prod`. Each database takes about **5 to 10 minutes**.

**Check:** in **RDS → Databases** in each region you see `wordpress-dev`, `wordpress-qa`
and `wordpress-prod`.

---

## Lesson 5: The application stack (WordPress web server)

**Goal:** open a working WordPress site in your browser, and SSH to the server.

### Concepts

The application stack reads from **two** upstream stacks and **one** variable set:

| From | What |
|---|---|
| `upstream_input "infrastructure"` | The VPC and the **public** subnets |
| `upstream_input "database"` | The database address and the password secret |
| `store "varset" "ssh"` | Your SSH public key and your IP address (class 3) |

```hcl
store "varset" "ssh" {
  name     = "ssh"
  category = "terraform"
}

# then: ssh_public_key = store.varset.ssh.ssh_public_key
```

### Code walkthrough (`stack_config/application/`)

| Component | Source | What it builds |
|---|---|---|
| `web_sg` | Public registry `terraform-aws-modules/security-group/aws` | A firewall: HTTP (80) and HTTPS (443) from the internet |
| `asg` | Your private registry `app.terraform.io/Sadykov/asg/aws` | 1 web server with WordPress, an SSH key pair, and port 22 from your IP only |

### Lab 5

1. Open **Projects → wordpress → application**. Approve `dev`, then `qa`, then `prod`.
2. In **EC2 → Instances** in **us-east-1**, copy the **Public IPv4 address** of `wordpress-dev`.
3. Wait about 3 minutes, then open `http://<public-ip>`. You see the WordPress install page.
4. SSH in:
   ```bash
   ssh -i ~/.ssh/wordpress-class.pem ec2-user@<public-ip>
   ```

**Check:** WordPress loads, and SSH logs you in as `ec2-user`.

---

## Lesson 6: Change and redeploy

**Goal:** see how one code change rolls out to every environment.

### Lab 6: pick one or more

1. **Add a tag.** In `stack_config/infrastructure/provider.tfcomponent.hcl`, add
   `Owner = "your-name"` under `default_tags`. Push it. All three deployments plan a change.
2. **Publish a new module version.** Change `instance_type` default in
   `class1_modules/modules/asg/variables.tf` to `t3.small`, push, and publish `1.1.0`
   (class 1, Lab 3). Push any change to the application stack. All three web servers update.
3. **Break it on purpose.** Rename `stack_config/application/provider.tfcomponent.hcl` to
   `provider.hcl` and run `terraform stacks validate`. Read the error, then fix it.

4. **Go private, the enterprise way.** In `stack_config/infrastructure/deployments.tfdeploy.hcl`,
   set `enable_nat = true` for `prod` and push. When it is applied, in
   `stack_config/application/deployments.tfdeploy.hcl` set `private_servers = true` and
   `enable_ssm = true` for `prod` and push. Only prod changes: its server moves to a private
   subnet with no public IP and no port 22. Log in the way class 4, Lab 5 shows (region
   `us-west-2`). This adds about $0.045 per hour for the NAT gateway.

> Ask: in Lab 6.2, why did the infrastructure and database stacks not change?
> Ask: in Lab 6.4, why should dev stay cheap and public while prod is private?

---

## Lesson 7: Clean up (always do this)

Delete things in the **opposite order** you created them:

| Step | What you delete | Where |
|---|---|---|
| 1 | The application stack's resources | HCP Terraform website |
| 2 | The database stack's resources | HCP Terraform website |
| 3 | The infrastructure stack's resources | HCP Terraform website |
| 4 | The project and the 3 stacks | Your laptop, `2_stack/` |
| 5 | The IAM role for stacks | Your laptop, `1_aws_iam/` |

> **Why this order?** The web server uses the database, and the database lives in the
> VPC. And HCP Terraform needs the IAM role to log in to AWS, so the role goes last.

### Steps 1 to 3: Tear down each stack

Do this for **application**, then **database**, then **infrastructure**:

1. Open **Projects → wordpress → `<stack name>`**.
2. Click **New configuration**. In **Configuration type**, choose **Tear down Stack**.
3. Type `teardown` and click **Start**.
4. Approve the destroy plan of each deployment (`dev`, `qa`, `prod`).
5. Wait until every deployment shows **0 resources** before the next stack.

### Steps 4 and 5: Your laptop

```bash
cd class6_stacks/2_stack
terraform destroy
cd ../1_aws_iam
terraform destroy
cd ../..
```

Type `yes` each time.

**Check:** the EC2 instances, RDS databases and `wordpress-*` VPCs are gone in all three
regions, and **IAM → Roles** no longer lists `hcp-terraform-wordpress`.

> The OIDC provider stays. It belongs to class 3. Delete it at the end of the course.

---

## Stacks vs workspaces

| Use **workspaces** when... | Use **stacks** when... |
|---|---|
| One configuration manages everything | Infrastructure is split into parts that pass data to each other |
| Environments must be strictly separate (compliance, blast radius) | The same infrastructure repeats across environments, regions or accounts |
| A CI/CD pipeline or branch-per-environment controls promotion | You want every environment rolled out from one place |

Features **only workspaces** have today: Sentinel/OPA policy sets (class 5), run triggers,
drift detection, run tasks.

Features **only stacks** have: deployments, deferred changes, linked stacks.

Source: [Compare Stacks and workspaces](https://developer.hashicorp.com/terraform/cloud-docs/stack-workspace)

---

## Troubleshooting

| Error or symptom | Cause | Fix |
|---|---|---|
| Lesson 1: `no matching OIDC provider` | Class 3 is not done, or was cleaned up | Do class 3 Lab 1 |
| Lesson 2: `variable set not found: ssh` | Class 3 Lab 2 is not done | Do class 3 Lab 2 |
| Stack shows **no configurations found** | Nothing pushed since the stack was created | Push a commit, or click **Fetch configuration from VCS** |
| `component not found` / `module not found` | Class 1 modules are not published, or the organization name is wrong | Do class 1 Lab 2. Check `Sadykov` in `source`. |
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Organization, project or stack name does not match the trust policy | Names in `1_aws_iam/variables.tf` must match HCP Terraform exactly |
| Database or application stack cannot read `upstream_input` | The upstream stack is not deployed yet, or `source` has the wrong organization | Deploy infrastructure, then database, then application |
| `Reference to undeclared provider configuration` | A stack file has the wrong ending, like `provider.hcl` | Rename it to end in `.tfcomponent.hcl` |
| WordPress page does not load | The boot script is still running | Wait 3 minutes. Use `http://`, not `https://`. |
| SSH: `Connection timed out` | Your IP changed since class 3 | Re-apply `class3_oidc_variable_sets/2_variable_set`, then push a change to the application stack |
| Plan waits a long time | The Free plan runs 1 operation at a time | Wait. Deployments take turns. |

---

## Cost and limits

| Item | Count | About |
|---|---|---|
| RDS `db.t4g.micro` | 3 | $0.05 per hour |
| EC2 `t3.micro` | 3 | $0.03 per hour |
| Public IPv4 addresses | 3 | $0.015 per hour |
| Secrets Manager secrets | 3 | $1.20 per month |

About **$0.10 per hour** in total. The VPC has no NAT gateway by default, so it costs
nothing. Each deployment with `enable_nat = true` (Lab 6.4) adds about $0.045 per hour.

**HCP Terraform Free plan:** 500 managed resources, 1 run at a time. Auto-approve rules
for deployments need a paid plan, so this class approves by hand.

---

## Homework

1. Draw the big picture from memory. Label each arrow.
2. Answer in one sentence each:
   - What is the difference between a component and a deployment?
   - What do `publish_output` and `upstream_input` do?
   - How many workspaces would you need for 3 layers × 3 environments? How many stacks?
3. **Stretch:** add a `staging` deployment in `us-west-1` with CIDR `10.40.0.0/16` to all
   three stacks. What else must change? (Hint: `publish_output`.)

## Further reading

- [Terraform Stacks overview](https://developer.hashicorp.com/terraform/language/stacks)
- [Authenticate a stack to AWS (OIDC)](https://developer.hashicorp.com/terraform/language/stacks/deploy/authenticate)
- [Pass data between stacks (linked stacks)](https://developer.hashicorp.com/terraform/language/stacks/deploy/pass-data)
- [Destroy a stack](https://developer.hashicorp.com/terraform/cloud-docs/stacks/destroy)
