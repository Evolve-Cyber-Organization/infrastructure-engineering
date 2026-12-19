# Class 7: The Pull Request Workflow

**Goal:** Nobody changes infrastructure by pushing straight to `main`. Every change goes
through a **pull request** that shows its plan, passes automatic checks, and gets a
review. After the merge, `dev` applies by itself and `prod` waits for a person.

This is how most companies run Terraform.

| | |
|---|---|
| **Length** | About 2 hours |
| **AWS cost** | **$0.** The app is one SSM parameter (standard parameters are free). |
| **Before this class** | Classes 1, 2 and 3. Class 4 is **not** needed: this class has its own small workspaces. |

---

## What you will learn

1. Why companies never `terraform apply` from a laptop, and never push straight to `main`
2. **Speculative plans:** HCP Terraform plans every pull request and posts the result on it
3. **Auto-apply** for `dev`, **manual approval** for `prod`
4. **GitHub Actions** checks: `fmt`, `validate` and the module tests from class 2
5. **Branch protection** (GitHub rulesets): `main` only changes through a passing, reviewed PR
6. **CODEOWNERS:** who must review which folders

---

## Concepts

### The workflow

```
 1. git checkout -b change-message       make a branch
 2. edit, commit, git push               push the branch, not main
 3. open a pull request                  ──▶ GitHub Actions: fmt, validate, module-tests
                                         ──▶ HCP Terraform: plan for pr-demo-dev and pr-demo-prod
 4. a reviewer reads the code AND the plans, then approves
 5. merge                                ──▶ pr-demo-dev:  plan + apply by itself
                                         ──▶ pr-demo-prod: plan, then waits for "Confirm & apply"
```

### Speculative plan

A **speculative plan** is a plan-only run. HCP Terraform starts one when a pull request
changes a workspace's folder. It can **never apply**, and it posts its result on the PR
as a check, with a link to the full plan.

The reviewer does not have to guess what the code will do. The plan shows it:
`1 to change`, `0 to destroy`.

> A reviewer who sees `1 to destroy` on a database knows to stop and ask questions.

### Auto-apply vs manual apply

| Workspace | `auto_apply` | After a merge |
|---|---|---|
| `pr-demo-dev` | `true` | Plans and applies by itself |
| `pr-demo-prod` | `false` | Plans, then waits for someone to click **Confirm & apply** |

So a mistake reaches `dev` first. Someone checks `dev`, then lets `prod` go.

### Two kinds of checks on a pull request

| Check | Run by | Catches |
|---|---|---|
| `fmt` | GitHub Actions | Code that is not formatted with `terraform fmt` |
| `validate` | GitHub Actions | Typos, missing variables, wrong arguments |
| `module-tests` | GitHub Actions | A module change that breaks a class 2 test |
| `Terraform Cloud/<org>/pr-demo-dev` and `.../pr-demo-prod` | HCP Terraform | Code that cannot plan against the **real** AWS account |

GitHub Actions checks are fast and need no cloud login. The HCP Terraform plans are slower,
but they talk to AWS through the OIDC role from class 3.

### Branch protection

A **ruleset** on `main` says:

- Changes must come through a **pull request**. Nobody can push to `main`, not even you.
- The **checks must pass** before the merge button turns green.
- A reviewer must **approve** (optional when you work alone; see Lab 5).

### CODEOWNERS

[`.github/CODEOWNERS`](../.github/CODEOWNERS) lists who owns which folders. When a PR
changes a folder, GitHub asks its owner for a review automatically. In a company, the
network team might own the VPC module and the database team the RDS module.

---

## Folders

```
class7_pull_request_workflow/
├── setup/   your laptop: creates pr-demo-dev and pr-demo-prod
└── app/     HCP Terraform: one SSM parameter, /pr-demo/<env>/message

.github/
├── workflows/terraform-checks.yml   the GitHub Actions checks
└── CODEOWNERS                       who reviews what
```

The `app/` is tiny on purpose. Everything you learn here works the same for the WordPress
workspaces in class 4.

### `setup/`

| Code | What it does |
|---|---|
| `data "tfe_project"` | Finds the `workspaces` project from class 3, with its `aws-oidc` variable set |
| `tfe_workspace` (×2) | `pr-demo-dev` (`auto_apply = true`) and `pr-demo-prod` (`auto_apply = false`). Both read `app/` and plan pull requests (`speculative_enabled = true`). |
| `tfe_variable` (×2) | `environment = dev` or `prod` |

> The class 3 role may only change SSM parameters whose names start with `/pr-demo/`. If you
> did class 3 before this class was added, run `terraform apply` in
> `class3_oidc_variable_sets/1_aws_oidc` again to get that permission.

---

## Lab 1: Create the workspaces

```bash
cd class7_pull_request_workflow/setup
terraform init
terraform apply
cd ../..
```

Now build the first version:

1. Open **pr-demo-dev**. Click **New run → Start**. The plan shows `1 to add`. It applies
   **by itself**.
2. Open **pr-demo-prod**. Click **New run → Start**. The plan stops at **Needs confirmation**.
   Click **Confirm & apply**.

**Check:** each workspace's **Outputs** tab shows `message = "hello from version 1"`.

> Ask: why did dev apply without asking, and prod did not?

---

## Lab 2: Your first pull request

1. Make a branch and change the message:
   ```bash
   git checkout -b change-message
   ```
   In `class7_pull_request_workflow/app/variables.tf`, change the default `message` to
   `"hello from version 2"`.
2. Commit and push the **branch**:
   ```bash
   git add .
   git commit -m "change message to version 2"
   git push -u origin change-message
   ```
3. On GitHub, click **Compare & pull request**, then **Create pull request**.
4. Wait a minute. At the bottom of the PR you see **5 checks**: `fmt`, `validate`,
   `module-tests`, and one **Terraform Cloud** check per workspace.
5. Click **Details** next to a Terraform Cloud check. You see the plan:
   `~ value = "hello from version 1" -> "hello from version 2"`, **1 to change**.
6. Back on the PR, click **Merge pull request**.
7. Watch HCP Terraform: `pr-demo-dev` applies by itself. `pr-demo-prod` waits. Read its
   plan, then click **Confirm & apply**.
8. Update your laptop:
   ```bash
   git checkout main
   git pull
   ```

**Check:** both workspaces' **Outputs** show `hello from version 2`.

> Ask: the speculative plan said `1 to change`. Could it have changed anything in AWS?

---

## Lab 3: Protect `main`

The checks only show up in the ruleset list after they have run once, which is why
this lab comes after Lab 2.

1. On GitHub, open your repo's **Settings → Rules → Rulesets → New ruleset → New branch ruleset**.
2. **Ruleset name:** `protect-main`. **Enforcement status:** `Active`.
3. **Target branches → Add target → Include default branch.**
4. Tick these rules:
   - **Restrict deletions**
   - **Block force pushes**
   - **Require a pull request before merging.** Set **Required approvals** to `0` if you
     work alone, or `1` if you pair with a classmate (Lab 5).
   - **Require status checks to pass.** Click **Add checks** and add `fmt`, `validate`
     and `module-tests`.
5. Click **Create**.

> Why not require the `Terraform Cloud/` checks too? They only report on PRs that change
> `class7_pull_request_workflow/app/`. A PR that changes a README would wait for them
> forever. The GitHub Actions checks run on **every** PR, so they are safe to require.
> The reviewer still reads the Terraform Cloud plans whenever they appear.

Test it. Try to push straight to `main`:

```bash
git commit --allow-empty -m "try to skip the PR"
git push
```

**Check:** GitHub refuses the push with a message that says the changes must be made
through a pull request. Undo the empty commit:

```bash
git reset --hard origin/main
```

> From now on, **every** change to this repo, in every class, goes through a pull request.
> That is the point. To turn it off later, see Clean up.

---

## Lab 4: A check blocks a bad change

1. Make a branch:
   ```bash
   git checkout -b messy-code
   ```
2. In `class7_pull_request_workflow/app/main.tf`, break the formatting. Change
   `name  = local.parameter_name` to `name=local.parameter_name`.
3. Commit, push the branch, and open a pull request.

**Check:** the `fmt` check fails with a red ✗, and the merge button is **blocked**. Click
**Details**: the log shows the line that is not formatted.

4. Fix it on your laptop, then push again:
   ```bash
   terraform fmt -recursive
   git add .
   git commit -m "terraform fmt"
   git push
   ```

**Check:** all checks pass and you can merge. Merge it, then `git checkout main && git pull`.

> Ask: the HCP Terraform plan passed even though `fmt` failed. Why? (Hint: is badly
> formatted code still valid code?)

---

## Lab 5: Review a classmate's pull request (pairs)

Skip this lab if you work alone.

1. Add your classmate to your repo: **Settings → Collaborators → Add people**.
2. In `.github/CODEOWNERS`, put your classmate's GitHub name after
   `/class7_pull_request_workflow/`. Open a PR for it and merge it.
3. In the `protect-main` ruleset, set **Required approvals** to `1` and tick
   **Require review from Code Owners**.
4. Open a PR that changes the message to `"hello from version 3"`.

**Check:** GitHub asks your classmate for a review by itself, and the merge button stays
blocked until they approve.

5. Your classmate opens the Terraform Cloud **Details** link, reads the plan, and approves
   with a comment such as "plan shows 1 change, 0 destroy, looks good". Then you merge.

> Ask: what should a reviewer look for in the plan, not only in the code?

---

## Clean up

1. Destroy the parameter in each workspace: open it, then **Settings → Destruction and
   Deletion → Queue destroy plan**. `pr-demo-dev` destroys by itself. `pr-demo-prod` needs
   **Confirm & apply**.
2. Delete the workspaces:
   ```bash
   cd class7_pull_request_workflow/setup
   terraform destroy
   cd ../..
   ```
3. **Optional:** to push straight to `main` again, open **Settings → Rules → Rulesets →
   protect-main** and set **Enforcement status** to `Disabled`.

---

## Troubleshooting

| Error or symptom | Cause | Fix |
|---|---|---|
| No Terraform Cloud checks on the PR | The PR does not change anything in `class7_pull_request_workflow/app/` (the workspaces only watch that folder) | Change a file in `app/` |
| A Terraform Cloud check says **Pending** for a long time | The Free plan runs one run at a time. The other workspace's plan is queued. | Wait |
| `AccessDeniedException` ... `ssm:PutParameter` | The class 3 role is older than this class | `terraform apply` in `class3_oidc_variable_sets/1_aws_oidc` |
| `no valid credential sources` | The `aws-oidc` variable set is not on the `workspaces` project | Check class 3 |
| A check is missing from **Add checks** in the ruleset | Checks only appear after they ran once | Do Lab 2 first, then type the check name |
| A PR waits forever for a check that never starts | The ruleset requires a check that does not run on that PR | Require only `fmt`, `validate` and `module-tests` |
| PR blocked: **Review required**, but you work alone | **Required approvals** is `1` | Set it to `0` |
| `push declined due to repository rule violations` | That is Lab 3 working | Push a branch and open a PR |

## Homework

1. Add a `qa` workspace between dev and prod. Which file in `setup/` do you change, and how
   many lines?
2. Today anyone with write access can click **Confirm & apply** on prod. How would a company
   allow only the platform team to do it? (Hint: HCP Terraform **teams** and project
   permissions.)
3. Add a fourth GitHub Actions check that runs `sentinel test` for the class 5 policies.
   (Hint: download the `sentinel` binary in a step, then run it in `class5_policy_as_code/policies`.)
