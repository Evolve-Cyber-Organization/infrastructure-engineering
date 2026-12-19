# Class 1: Write Modules and Publish Them to the Private Registry

**Goal:** you have three modules (`vpc`, `rds`, `asg`) in your organization's private
registry, ready for classes 4 and 6 to use.

| | |
|---|---|
| **Length** | About 1.5 hours |
| **AWS cost** | $0. Nothing is created in AWS. |
| **Before this class** | Finish "Before the first class" in the [main README](../README.md) |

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
  source = "app.terraform.io/Sadykov/vpc/aws"   # where the module lives
  version = "~> 1.0"                             # which version

  name = "wordpress-dev"                         # inputs
  cidr = "10.10.0.0/16"
}

# outputs: module.vpc.vpc_id, module.vpc.private_subnets, ...
```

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

## Lab 2: Publish the modules

### Concepts

The private registry reads your modules from GitHub. All three modules live in **one**
repo, so each module says which **folder** to read (`source_directory`).

We use **branch-based publishing**: the registry reads the `main` branch. The first
version is `1.0.0`.

### Code walkthrough (`publish/`)

| File | What it does |
|---|---|
| `terraform.tf` | Needs the `tfe` provider (it manages HCP Terraform) |
| `provider.tf` | Logs in with your `terraform login` token |
| `variables.tf` | Your organization, your repo, and the `modules` map (`name → { source_directory, version }`) |
| `data.tf` | Finds your GitHub App connection |
| `main.tf` | One `tfe_registry_module` per module (sets its *first* version), plus a `terraform_data.publish_version` that publishes later versions |
| `publish_version.sh` | Publishes one version through the HCP Terraform API (the `tfe` provider can only set the *first* version) |
| `outputs.tf` | The `source` address of each module |

### Steps

1. Make sure your code is pushed to GitHub (`git push`). The registry reads from GitHub,
   not from your laptop.
2. Publish:
   ```bash
   cd class1_modules/publish
   terraform init
   terraform apply
   cd ../..
   ```
3. Look at the output `module_sources`. You use these addresses in classes 4 and 6.

**Check:** in HCP Terraform, open **Registry → Modules**. You see `vpc`, `rds` and `asg`,
each at version **1.0.0**. Click one and read its **Inputs** and **Outputs** tabs.
HCP Terraform built them from your `variables.tf` and `outputs.tf`.

---

## Lab 3: Publish new versions

The `tfe` provider can only set a module's **first** version. To publish more,
bump that module's `version` in `publish/variables.tf` and apply:
`terraform_data.publish_version` then calls `publish_version.sh` (the HCP API)
to publish it. The `modules` map is keyed per module, so **bumping one module's
version publishes only that module** — the others are left exactly as they are.

> Branch-based publishing reads the **main** branch, so always **push** your
> change to GitHub *before* `terraform apply`.

### Grow `vpc` from 1.0.0 to 1.3.0 — one small README edit per version

`modules/vpc/README.md` starts as a short stub. Add one section per version:

| Version | Small change to `modules/vpc/README.md` | In `publish/variables.tf` |
|---|---|---|
| 1.1.0 | add a `## Usage` example | `vpc = { ..., version = "1.1.0" }` |
| 1.2.0 | add an `## Inputs` table (name, cidr, enable_nat) | `version = "1.2.0"` |
| 1.3.0 | add an `## Outputs` table (vpc_id, private_subnets, ...) | `version = "1.3.0"` |

For each row:

```bash
# 1. edit modules/vpc/README.md — add this version's section
# 2. push it to main (the registry reads GitHub, not your laptop):
git add modules/vpc/README.md
git commit -m "vpc: README for 1.1.0"
git push
# 3. bump ONLY vpc's version in publish/variables.tf, then:
cd class1_modules/publish
terraform apply   # plan replaces terraform_data.publish_version["vpc"] only
cd ../..
```

**Check:** open **Registry → Modules → vpc**. A new version appears each time,
and its page shows the README section you just added. `rds` and `asg` stay at
`1.0.0` until you bump *their* version.

> Ask: classes 4 and 6 use `version = "~> 1.0"`. Will they pick up `1.1.0`? Will they pick up `2.0.0`?

### Version rules (semantic versioning)

| Change | Example | When |
|---|---|---|
| **Patch** | 1.0.0 → 1.0.1 | Bug fix. Nothing breaks. |
| **Minor** | 1.0.0 → 1.1.0 | New feature, such as a new optional input. Nothing breaks. |
| **Major** | 1.0.0 → 2.0.0 | Something breaks, such as a renamed input. Users must change their code. |

---

## Clean up

Keep the modules until you finish class 6. They cost nothing. To remove them at the end:

```bash
cd class1_modules/publish
terraform destroy
cd ../..
```

---

## Troubleshooting

| Error or symptom | Cause | Fix |
|---|---|---|
| Module shows **no versions** | The code is not on GitHub yet | `git push`, then wait a minute |
| `Repository doesn't exist or isn't accessible` | The GitHub App cannot see your repo | GitHub → **Settings → Applications → Terraform Cloud → Configure**, add your copy of the repo |
| `Module not installed` when you use the module | `source` has the wrong organization, or you are not logged in | Check the `Sadykov` part of `source`, run `terraform login` |

## Homework

1. Add a new optional input to `modules/vpc`, such as `enable_dns_hostnames` (default `true`).
   Publish it as version `1.1.0`. (Look at how `enable_nat` is done.)
2. Why do modules have no `provider` block?
3. What is the difference between a patch, minor and major version?
