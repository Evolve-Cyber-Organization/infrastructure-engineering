# Class 4: Workspaces

**Goal:** WordPress runs on AWS, built by three HCP Terraform **workspaces** that use your
modules from class 1 and the AWS login from class 3.

| | |
|---|---|
| **Length** | About 2 hours |
| **AWS cost** | About **$0.03 per hour** (1 database, 1 web server). Clean up the same day. |
| **Before this class** | Classes 1 and 3 |

---

## What you will learn

1. What a **workspace** is: one configuration, one state, its own variables and runs
2. **VCS-driven runs:** push to GitHub and HCP Terraform plans for you
3. **Workspace variables** vs **variable sets**
4. How workspaces share data with **`terraform_remote_state`**
5. How **run triggers** chain workspaces together
6. How to use modules from your **private registry**

---

## Concepts

### What is a workspace?

| A workspace has | Example |
|---|---|
| Its own **code** (a folder in GitHub) | `class4_workspaces/database` |
| Its own **state** | Which database exists, its address |
| Its own **variables** | `environment = dev`, `region = us-east-1` |
| Its own **runs** (plan and apply) | Run #3: "added an output" |

One workspace = one **layer** in **one** environment. We build 3 layers for `dev`:

```
infrastructure-dev ──run trigger──▶ database-dev ──run trigger──▶ application-dev
   (VPC)               reads VPC       (RDS)         reads VPC + DB    (web server)
```

### Sharing data: `terraform_remote_state`

The database needs the VPC ID from `infrastructure-dev`. It reads that workspace's outputs:

```hcl
data "terraform_remote_state" "infrastructure" {
  backend = "remote"
  config = {
    organization = "Sadykov"
    workspaces = { name = "infrastructure-dev" }
  }
}

# then: data.terraform_remote_state.infrastructure.outputs.vpc_id
```

A workspace can only read another workspace's state if it is **allowed to**. The setup
gives `database-dev` and `application-dev` that permission (`remote_state_consumer_ids`).

### Run triggers

A **run trigger** says: "when workspace A finishes an apply, start a plan in workspace B".
Change the VPC, and the database and web server plan again by themselves.

### Where variables come from

| Variable | Set by | Reaches |
|---|---|---|
| `TFC_AWS_PROVIDER_AUTH`, `TFC_AWS_RUN_ROLE_ARN` | `aws-oidc` variable set (class 3) | Every workspace in the project |
| `ssh_public_key`, `ssh_allowed_cidr` | `ssh` variable set (class 3) | Every workspace in the project |
| `environment`, `region` | **Workspace variables** (`setup/`) | Each workspace |
| `vpc_cidr` | **Workspace variable** (`setup/`) | Only `infrastructure-dev` |

---

## Folders

```
class4_workspaces/
├── setup/            your laptop: creates the 3 workspaces, their variables, sharing and triggers
├── infrastructure/   HCP Terraform: VPC (your vpc module)
├── database/         HCP Terraform: MySQL (your rds module + a security group)
└── application/      HCP Terraform: web server (your asg module + a security group)
```

Each workspace folder has the usual files. Two things to notice:

- `provider.tf` has **no keys**. The `aws-oidc` variable set logs in.
- `main.tf` uses your modules: `source = "app.terraform.io/Sadykov/vpc/aws"`.

AWS names start with `wordpress-ws-dev` ("ws" = workspaces class), so they never clash
with class 6.

### `setup/`

| Code | What it does |
|---|---|
| `data "tfe_project"` | Finds the `workspaces` project from class 3 |
| `tfe_workspace` (×3) | `infrastructure-dev`, `database-dev`, `application-dev`. Each watches its own folder (`trigger_patterns`). |
| `tfe_variable` | `environment`, `region` for all three, `vpc_cidr` for infrastructure |
| `tfe_workspace_settings` | Who may read whose state |
| `tfe_run_trigger` (×2) | infrastructure → database → application |

---

## Lab 1: Create the workspaces

```bash
cd class4_workspaces/setup
terraform init
terraform apply
cd ../..
```

**Check:** in HCP Terraform, open **Projects → workspaces**. You see `hello-aws` (class 3)
and the three new workspaces. Open `infrastructure-dev → Variables`. You see the workspace
variables, and below them the two **variable sets**.

---

## Lab 2: Build the layers, one at a time

1. Open **infrastructure-dev**. Click **New run → Start**. Read the plan: a VPC, 6 subnets
   and route tables. Click **Confirm & apply**.
2. When it finishes, open **database-dev**. A plan already started by itself: that is the
   **run trigger**. Confirm & apply. The database takes **5 to 10 minutes**.
3. Open **application-dev**. Its plan started by itself too. Confirm & apply.

**Check:** each workspace's **Outputs** tab shows its values. `database-dev` shows
`db_endpoint`.

---

## Lab 3: Open WordPress, then SSH in

1. In the AWS console, open **EC2 → Instances** in **us-east-1**. Copy the **Public IPv4
   address** of the `wordpress-ws-dev` instance.
2. Wait about 3 minutes, then open `http://<public-ip>`. You see the WordPress install page.
3. SSH in with the key from class 3:
   ```bash
   ssh -i ~/.ssh/wordpress-class.pem ec2-user@<public-ip>
   ```
   On the server, look at the WordPress settings, then type `exit`:
   ```bash
   sudo grep DB_HOST /var/www/html/wp-config.php
   ```

> Ask: SSH works from your laptop. Would it work from a friend's laptop? Why not?

---

## Lab 4: Change one layer

1. In `class4_workspaces/application/variables.tf`, change the default `instance_type` to `t3.small`.
2. Commit and push.

**Check:** only `application-dev` starts a run. The other workspaces watch other folders.

> Ask: why did `infrastructure-dev` not run?

---

## Clean up

Destroy in **reverse order**: application, then database, then infrastructure.

For each workspace: open it, then **Settings → Destruction and Deletion → Queue destroy
plan**, and **Confirm & apply**.

Then delete the workspaces:

```bash
cd class4_workspaces/setup
terraform destroy
cd ../..
```

> Keep the class 3 project and variable sets. Class 5 uses these workspaces, so do class 5
> **before** you clean up class 4.

---

## Troubleshooting

| Error or symptom | Cause | Fix |
|---|---|---|
| `Module not installed` / `module not found` | Class 1 modules are not published, or the organization name is wrong | Do class 1 Lab 2. Check `Sadykov` in `source`. |
| `Unable to find remote state` | The upstream workspace has not been applied, or it does not share its state | Apply infrastructure first. Check `tfe_workspace_settings` in `setup/`. |
| `No value for required variable` | A workspace variable is missing | Check the workspace's **Variables** tab |
| `no valid credential sources` | The `aws-oidc` variable set is not on the project | Check class 3 |
| WordPress page does not load | The boot script is still running | Wait 3 minutes. Use `http://`, not `https://`. |
| SSH: `Connection timed out` | Your IP changed since class 3 | Run `terraform apply` in `class3_oidc_variable_sets/2_variable_set` again, then re-run `application-dev` |

## Homework

1. Add a `qa` environment. What would you need to copy and change? (Count the workspaces.)
2. Class 6 builds `dev`, `qa` and `prod` with **stacks**. Before class 6, write down
   what was hard about adding environments with workspaces.
