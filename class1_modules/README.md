# Class 1: Write Modules and Publish Them to the Private Registry

**Goal:** you have three modules (`vpc`, `rds`, `asg`) in your organization's private
registry, ready for classes 4 and 6 to use.

| | |
|---|---|
| **Length** | About 1.5 hours |
| **AWS cost** | $0. Nothing is created in AWS. |
| **Before this class** | Finish "Before the first class" in the [main README](../README.md) |

> ### Start here: fork this repo
> You'll **publish from your own fork** (you need to push git tags, and this repo
> is read-only). Click **Fork** at the top of the repo, then follow along — every
> command below is run in **your fork**, inside your lab. The one-time account
> setup (HCP org, GitHub connection, `setenv.sh`) is in **Lab 2 → One-time setup**.

---

## What you will learn

1. What a **module** is, and how its files are organized
2. How to use **registry modules** inside your own module
3. What the **private registry** is
4. How to **publish** a module from a folder in a GitHub repo
5. How to **use** a published module, and how to publish a new **version**

---

## Concepts

### What is a module?

A module is a folder of Terraform code that you can reuse. You give it **inputs**
(variables), it builds **resources**, and it gives back **outputs**.

```hcl
module "vpc" {
  source  = "app.terraform.io/YOUR_ORG/vpc/aws"  # where the module lives
  version = "~> 1.0"                              # which version

  name = "wordpress-dev"                          # inputs
  cidr = "10.10.0.0/16"
}

# outputs: module.vpc.vpc_id, module.vpc.private_subnets, ...
```

> `YOUR_ORG` is **your own** free HCP Terraform organization — you publish these
> modules there in Lab 2. The shared class repo is read-only, so everyone gets
> their own private registry and nobody collides.

### Rules for a good module

- **No `provider` block.** The code that uses the module decides the region and the login.
- **Inputs in `variables.tf`, outputs in `outputs.tf`.** Anyone can see what goes in and what comes out.
- **Small and focused.** One job per module.

### Public registry vs private registry

| | Public registry | Private registry |
|---|---|---|
| Address | `registry.terraform.io` | `app.terraform.io` |
| Who can use it | Everyone | Only your organization |
| Source format | `terraform-aws-modules/vpc/aws` | `app.terraform.io/<ORG>/<NAME>/<PROVIDER>` |

Our modules use public registry modules inside them (`terraform-aws-modules/vpc/aws`,
`terraform-aws-modules/autoscaling/aws`). Then we publish **our** modules to the private registry.

---

## The modules

```
class1_modules/
├── modules/
│   ├── vpc/     a VPC with 3 public and 3 private subnets
│   ├── rds/     a MySQL database and its subnet group
│   └── asg/     an Auto Scaling group with 1 WordPress web server
└── publish/     publishes the 3 modules to your private registry
```

### `modules/vpc`

| File | What it holds |
|---|---|
| `terraform.tf` | Needs the `aws` provider |
| `data.tf` | Looks up the availability zones in the region |
| `locals.tf` | Picks 3 zones and works out the subnet CIDRs from the VPC CIDR |
| `main.tf` | Calls the public registry module `terraform-aws-modules/vpc/aws` |
| `variables.tf` | `name`, `cidr`, `enable_nat` (default `false`) |
| `outputs.tf` | `vpc_id`, `vpc_cidr`, `private_subnets`, `public_subnets`, the subnet CIDRs, `nat_public_ips` |

With `cidr = "10.10.0.0/16"`, the private subnets are `10.10.1-3.0/24` and the public
subnets are `10.10.101-103.0/24`.

`enable_nat = true` adds **one NAT gateway** (about $0.045 per hour). Servers in private
subnets can then reach the internet to install software, but nobody on the internet can
reach them. It is off by default because it costs money.

### `modules/rds`

| File | What it holds |
|---|---|
| `main.tf` | A DB subnet group and a MySQL 8.0 database |
| `locals.tf` | The engine version, database name and username |
| `variables.tf` | `name`, `subnet_ids`, `security_group_id`, `instance_class` (default `db.t4g.micro`) |
| `outputs.tf` | `endpoint`, `password_secret_arn` |

The password is **never in the code**. `manage_master_user_password = true` tells RDS to
create it and keep it in AWS Secrets Manager.

### `modules/asg`

| File | What it holds |
|---|---|
| `data.tf` | Looks up the latest **Amazon Linux 2023** image and the current region |
| `locals.tf` | Fills the database address into the boot script. Turns SSH on if a key is given. |
| `user_data.sh` | Boot script: installs Apache, PHP and WordPress, then connects WordPress to the database |
| `main.tf` | An IAM policy (read only its own password), an optional SSH key pair and port 22 rule, and the public registry module `terraform-aws-modules/autoscaling/aws` |
| `variables.tf` | `name`, `subnet_ids`, `security_group_id`, `instance_type`, `db_endpoint`, `db_password_secret_arn`, `ssh_public_key`, `ssh_allowed_cidr`, `public_ip` (default `true`), `enable_ssm` (default `false`) |
| `outputs.tf` | `autoscaling_group_name` |

`enable_ssm = true` adds the AWS policy `AmazonSSMManagedInstanceCore` to the server's role,
so you can log in with **SSM Session Manager**, and it **closes port 22**. `public_ip = false`
is for servers in private subnets. Class 4, Lab 5 uses both.

---

## Lab 1: Read and check the modules

```bash
cd class1_modules/modules/vpc
terraform init
terraform validate
cd ../../..
```

Do the same for `rds` and `asg`.

> Ask: why can you not run `terraform apply` in a module folder?

---

## Lab 2: Publish the modules to your own registry

### Concepts

The registry publishes a module from a **VCS repo**: you **register** the module
once with `terraform apply`, and then you **release a version by pushing a git
tag** — the registry imports it automatically. Because you need to push tags, you
work from **your own fork**, and you publish to **your own** free HCP Terraform
org — so you never collide with a classmate.

### One-time setup

State lives in an HCP workspace, but `setenv.sh` creates it for you — so setup is
just identity/access:

1. **Fork this repo** on GitHub. You publish from your fork because you need to
   push tags (the class repo is read-only).
2. **Clone YOUR fork in the lab** (the lab no longer ships the repo — you bring
   your own):
   ```bash
   cd ~ && git clone https://github.com/<your-username>/infrastructure-engineering
   ```
3. **Create a free HCP Terraform org:** https://app.terraform.io
4. **Connect GitHub to your org:** HCP → **Settings → Version Control → Providers
   → Connect to GitHub (GitHub App)**, and allow it to see your fork. This
   installs the "HCP Terraform" GitHub App on your account.

### Register the modules (one `terraform apply`)

Log in first (so `setenv.sh` can create your state workspace), then:

```bash
cd ~/infrastructure-engineering/class1_modules/publish
terraform login            # FIRST — setenv needs the token to create your workspace
source setenv.sh Sadykov   # sets vars + creates the class1-modules workspace (Local exec)
terraform init
terraform apply            # registers vpc, rds, asg as tag-based modules
```

You don't edit any `.tf` file and you don't touch the HCP UI — everyone runs the
identical commands; only the `source setenv.sh <org>` argument differs per person.
(`source` it, don't execute it — see the detailed `publish/README.md`.)

They appear in **Registry → Modules** with **no versions yet** — tags add those.
`terraform output release_v1_0_0` prints the exact tag command for each module.

### Release v1.0.0 (push a tag per module)

```bash
cd ~/infrastructure-engineering     # the repo root of your fork
git tag vpc-v1.0.0 && git push origin vpc-v1.0.0
git tag rds-v1.0.0 && git push origin rds-v1.0.0
git tag asg-v1.0.0 && git push origin asg-v1.0.0
```

Each tag's prefix (`vpc-`, `rds-`, `asg-`) selects which module to publish.

Use a module from any config with:

```hcl
module "vpc" {
  source  = "app.terraform.io/YOUR_ORG/vpc/aws"
  version = "~> 1.0"
  # ...inputs (see the module's own README)
}
```

**Check:** in HCP Terraform, open **Registry → Modules**. Within a minute `vpc`,
`rds` and `asg` show version **1.0.0**. Click one and read its **Inputs** and
**Outputs** tabs — HCP built them from your `variables.tf` and `outputs.tf`.

---

## Lab 3: Publish new versions

Versions are **immutable** — you don't edit a version, you **push a new tag**.
Make a change, commit it, then tag the next semver. The tag's prefix picks the
module, so tagging `vpc-v1.1.0` publishes only `vpc` — `rds` and `asg` are
untouched, and nobody else is affected (it's your fork and your registry).

> No more `terraform apply` here — you registered the modules in Lab 2, and the
> registry now watches your tags.

### Grow `vpc` from 1.0.0 to 1.3.0 — one small README edit per version

`modules/vpc/README.md` starts short. Add one section per version:

| Version | Small change to `modules/vpc/README.md`           | Tag          |
|---------|---------------------------------------------------|--------------|
| 1.1.0   | add a `## Usage` example                          | `vpc-v1.1.0` |
| 1.2.0   | add an `## Inputs` table (name, cidr, enable_nat) | `vpc-v1.2.0` |
| 1.3.0   | add an `## Outputs` table (vpc_id, public_subnets)| `vpc-v1.3.0` |

For each row:

```bash
cd ~/infrastructure-engineering
# 1. edit modules/vpc/README.md — add this version's section
# 2. commit it, then tag + push to release:
git add class1_modules/modules/vpc/README.md
git commit -m "vpc: README for 1.1.0"
git tag vpc-v1.1.0
git push origin main vpc-v1.1.0
```

**Check:** open **Registry → Modules → vpc**. A new version appears within a
minute, and its page shows the README section you just added. `rds` and `asg`
stay at `1.0.0` until you tag *their* next version.

> Ask: classes 4 and 6 use `version = "~> 1.0"`. Will they pick up `1.1.0`? Will they pick up `2.0.0`?

### Version rules (semantic versioning)

| Change | Example | When |
|---|---|---|
| **Patch** | 1.0.0 → 1.0.1 | Bug fix. Nothing breaks. |
| **Minor** | 1.0.0 → 1.1.0 | New feature, such as a new optional input. Nothing breaks. |
| **Major** | 1.0.0 → 2.0.0 | Something breaks, such as a renamed input. Users must change their code. |

---

## Clean up

Keep the modules until you finish class 6. They cost nothing (nothing runs in AWS).
To remove one at the end, delete it in your own registry: **HCP Terraform →
Registry → Modules → (pick the module) → Settings → Delete module**.

---

## Troubleshooting

| Error or symptom | Cause | Fix |
|---|---|---|
| `init`/`apply` fails on auth | Not logged in | `terraform login` |
| Publish vars empty | Env not set | `source setenv.sh <your-hcp-org>` (source it, don't execute) |
| setenv "Not logged in… skipping" | Sourced before `terraform login` | `terraform login`, then re-run `source setenv.sh <org>` (it creates the workspace) |
| Module registered but shows **no versions** | No tag pushed yet, or wrong prefix | Push `vpc-v1.0.0` (prefix + `v` + semver) |
| Tag pushed but no new version | Tag didn't match `prefix + semver` | Use exactly `vpc-v1.2.3` style |
| `could not find github app installation` | GitHub not connected to your org | Connect GitHub to your HCP org (one-time setup, step 3) |
| `Module not installed` when you use it | Wrong org in `source`, or not logged in | Use `app.terraform.io/YOUR_ORG/vpc/aws`; `terraform login` |

## Homework

1. Add a new optional input to `modules/vpc`, such as `enable_dns_hostnames` (default `true`).
   Release it as version `1.1.0` by pushing the tag `vpc-v1.1.0`. (Look at how `enable_nat` is done.)
2. Why do modules have no `provider` block?
3. What is the difference between a patch, minor and major version?
