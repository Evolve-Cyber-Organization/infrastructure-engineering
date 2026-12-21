# Publishing the modules to your private registry

You publish to **your own** HCP Terraform registry, from **your own fork** of this
repo. `terraform apply` *registers* each module once; after that you release a new
version by **pushing a git tag** — the registry imports it automatically.

State lives in an HCP Terraform workspace — but you don't create it by hand:
`setenv.sh` creates it (Local execution) for you. One-time setup is just
identity/access:

1. **Fork this repo** on GitHub (button top-right). You publish from your fork
   because you need to push tags, and the class repo is read-only.
2. **Clone YOUR fork in the lab** and work from it:
   ```bash
   cd ~
   git clone https://github.com/<your-username>/infrastructure-engineering
   cd infrastructure-engineering/class1_modules/publish
   ```
3. **Create a free HCP Terraform org:** https://app.terraform.io
4. **Connect GitHub to your org:** HCP → your org → **Settings → Version Control →
   Providers → Connect to GitHub (GitHub App)**, and give it access to your fork.
   This also installs the "HCP Terraform" GitHub App on your account (the config
   finds it automatically). *(This is the only browser step — the registry has to
   be allowed to read your repo.)*

## Register the modules (`terraform apply`, once)

Log in first, then one `source` line sets the env **and creates your state
workspace**. Pass your **HCP org**; your fork is auto-detected from your clone:

```bash
cd ~/infrastructure-engineering/class1_modules/publish   # your fork's clone
terraform login               # FIRST — setenv needs the token to make your workspace
source setenv.sh Sadykov      # sets env + creates the class1-modules workspace (Local exec)
terraform init
terraform apply
```

You don't type any `export`s — that one `source` line sets them all. If your
fork isn't detected correctly (e.g. you cloned the upstream, not your fork),
pass it as a second argument:

```bash
source setenv.sh Sadykov farrukh90/infrastructure-engineering
```

> **⚠️ `source` it — don't execute it.** Run `source setenv.sh Sadykov` (or
> `. setenv.sh Sadykov`), **not** `./setenv.sh` or `bash setenv.sh`. The script
> `export`s variables into your shell; if you execute it, they vanish the moment it
> exits and Terraform won't see them. The guard stops you with
> `Run me as: source setenv.sh <hcp-org>` if you run it the wrong way.

Confirm it worked — you should see `✓ Created state workspace 'class1-modules'`
(or `ready`) in the output, and these should print your org/workspace and fork:

```bash
echo "$TF_CLOUD_ORGANIZATION / $TF_WORKSPACE"
echo "$TF_VAR_github_repo"
```

If they come back empty, you executed the script instead of sourcing it — re-run
`source setenv.sh Sadykov`. If you see "Not logged in… skipping", run
`terraform login` first, then re-run `source setenv.sh Sadykov`.

You don't edit any `.tf` file — `setenv.sh` sets everything through the
environment, so everyone runs the identical commands.

This registers `vpc`, `rds` and `asg` as **tag-based** modules pointing at your
fork. They show up in **Registry → Modules** with *no versions yet* — tags add
those next. `terraform output release_v1_0_0` prints the exact tag command for each.

## Release a version (push a git tag)

Each module has its own tag prefix, so a tag releases only that module:

```bash
# from the repo root, in your fork
git tag vpc-v1.0.0 && git push origin vpc-v1.0.0   # publishes vpc 1.0.0
git tag rds-v1.0.0 && git push origin rds-v1.0.0   # publishes rds 1.0.0
git tag asg-v1.0.0 && git push origin asg-v1.0.0   # publishes asg 1.0.0
```

The registry imports each tag within a minute. **No more `terraform apply`** — the
registration already told HCP to watch your tags.

## Release a NEW version

Versions are **immutable** — you don't edit a version, you push a new tag. Make
your change, commit it, then tag the next semver:

```bash
# after editing modules/vpc/... and committing
git tag vpc-v1.1.0 && git push origin vpc-v1.1.0   # publishes vpc 1.1.0
```

Grow `vpc` `1.0.0 → 1.3.0`, one small change per version:

| Version | Small change to `modules/vpc/README.md`                  | Tag           |
|---------|----------------------------------------------------------|---------------|
| 1.1.0   | add a `## Usage` example                                 | `vpc-v1.1.0`  |
| 1.2.0   | add an `## Inputs` table (`name`, `cidr`, `enable_nat`)  | `vpc-v1.2.0`  |
| 1.3.0   | add an `## Outputs` table (`vpc_id`, `public_subnets`, …)| `vpc-v1.3.0`  |

## Use a module

```hcl
module "vpc" {
  source  = "app.terraform.io/YOUR_ORG/vpc/aws"
  version = "~> 1.0"
  # ...inputs (see the module's own README)
}
```

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `Run me as: source setenv.sh` | You executed the script | Run `source setenv.sh Sadykov` (or `. setenv.sh Sadykov`), not `./setenv.sh` |
| Env vars empty after running it | Executed instead of sourced | `source setenv.sh Sadykov`, then re-check with the `echo` commands above |
| `init`/`apply` fails on auth | Not logged in | `terraform login`, then re-run `source setenv.sh Sadykov` |
| setenv says "Not logged in… skipping" | You sourced it before `terraform login` | `terraform login` first, then `source setenv.sh Sadykov` (it creates the workspace) |
| setenv "Couldn't create workspace (HTTP 4xx)" | Wrong org name, or token can't create workspaces | Check the org is exactly `Sadykov`; confirm `terraform login` succeeded |
| `Invalid workspace selection` on init | Workspace wasn't created (you skipped/failed setenv) | Re-run `source setenv.sh Sadykov` after `terraform login` |
| Module registered but **no versions** | No tag pushed yet, or wrong prefix | Push `vpc-v1.0.0` (prefix + `v` + semver) |
| `could not find github app installation` | GitHub not connected to your org, or wrong owner | Connect GitHub (step 3); `github_repo` owner must match |
| Tag pushed but no version appears | Tag didn't match `prefix + semver` | Use exactly `vpc-v1.2.3` style |
