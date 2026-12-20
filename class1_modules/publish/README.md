# Publishing the modules to your private registry

You publish to **your own** HCP Terraform registry, from **your own fork** of this
repo. `terraform apply` *registers* each module once; after that you release a new
version by **pushing a git tag** — the registry imports it automatically.

## One-time setup

1. **Fork this repo** on GitHub (button top-right). You publish from your fork
   because you need to push tags, and the class repo is read-only.
2. **Create a free HCP Terraform org:** https://app.terraform.io
3. **Connect GitHub to your org:** HCP → your org → **Settings → Version Control →
   Providers → Connect to GitHub (GitHub App)**, and give it access to your fork.
   This also installs the "HCP Terraform" GitHub App on your account (the config
   finds it automatically).
4. **Make the state workspace Local-execution.** In HCP create (or let `init`
   create) the workspace `class1-modules`, then **Settings → General → Execution
   Mode → Local → Save**. We run the `tfe` provider with your local login token;
   HCP only stores the state.
5. **Log in from your lab terminal:**
   ```bash
   terraform login
   ```

## Register the modules (`terraform apply`, once)

Give `setenv.sh` your HCP org and your fork, then run the Terraform commands:

```bash
cd ~/class/infrastructure-engineering/class1_modules/publish
source setenv.sh <hcp-org> <owner/repo>      # e.g. Sadykov farrukh90/infrastructure-engineering
terraform login       # once
terraform init
terraform apply
```

So for the example org/fork:

```bash
source setenv.sh Sadykov farrukh90/infrastructure-engineering
```

> **Two ways to pass your values:**
> - **Arguments (nothing to edit):** `source setenv.sh <hcp-org> <owner/repo>` — as above.
> - **Edit the file:** change the two defaults at the top of `setenv.sh`, then just `source setenv.sh`.
>
> **⚠️ `source` it — don't execute it.** Run `source setenv.sh ...` (or `. setenv.sh ...`),
> **not** `./setenv.sh` or `bash setenv.sh`. The script `export`s environment variables
> into your shell; if you execute it, those exports vanish the moment it exits and
> Terraform won't see them. The guard stops you with `Run me as: source setenv.sh ...`
> if you run it the wrong way.

Confirm it worked — these should print your org, `class1-modules`, and your fork:

```bash
echo "$TF_CLOUD_ORGANIZATION / $TF_WORKSPACE"
echo "$TF_VAR_github_repo"
```

If they come back empty, you executed the script instead of sourcing it — re-run
`source setenv.sh`.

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
| `Run me as: source setenv.sh` | You executed the script | Run `source setenv.sh` (or `. setenv.sh`), not `./setenv.sh` |
| Env vars empty after running it | Executed instead of sourced | `source setenv.sh`, then re-check with the `echo` commands above |
| `init`/`apply` fails on auth | Not logged in | `terraform login` |
| Remote run fails, token missing | Workspace is Remote-execution | Set Execution Mode → **Local** |
| Module registered but **no versions** | No tag pushed yet, or wrong prefix | Push `vpc-v1.0.0` (prefix + `v` + semver) |
| `could not find github app installation` | GitHub not connected to your org, or wrong owner | Connect GitHub (step 3); `github_repo` owner must match |
| Tag pushed but no version appears | Tag didn't match `prefix + semver` | Use exactly `vpc-v1.2.3` style |
