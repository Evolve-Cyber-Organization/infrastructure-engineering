# HCP Terraform Course: Modules, Workspaces and Stacks

A hands-on course in seven classes. Each class builds on the one before. By the end you
run **WordPress on AWS** in several environments, built from **your own modules** in
**your own private registry**, first with **workspaces** and then with **stacks**. The last
class teaches the **pull request workflow** that companies use to change all of it safely.

| Class | Folder | You learn | AWS cost |
|---|---|---|---|
| 1 | [`class1_modules`](class1_modules/README.md) | Write modules and publish them to the private registry | $0 |
| 2 | [`class2_module_testing`](class2_module_testing/README.md) | Test modules with `terraform test` and mock providers | $0 |
| 3 | [`class3_oidc_variable_sets`](class3_oidc_variable_sets/README.md) | Log in to AWS without keys (OIDC), variable sets, SSH keys | $0 |
| 4 | [`class4_workspaces`](class4_workspaces/README.md) | Workspaces, VCS runs, workspace variables, remote state, run triggers | ~$0.03/hour |
| 5 | [`class5_policy_as_code`](class5_policy_as_code/README.md) | Sentinel policies that check every plan | $0 extra |
| 6 | [`class6_stacks`](class6_stacks/README.md) | Stacks, deployments, linked stacks | ~$0.10/hour |
| 7 | [`class7_pull_request_workflow`](class7_pull_request_workflow/README.md) | Pull requests, speculative plans, GitHub Actions checks, branch protection, CODEOWNERS | $0 |

---

## How the classes connect

```
 Class 1  modules/ (vpc, rds, asg) ──publish──▶  Private registry
                                                  app.terraform.io/<org>/<name>/aws
 Class 2  tests/  ──tests──▶ the same modules           │
                                                        │ used by
 Class 3  OIDC role + variable sets ───────────┐        │
                                               ▼        ▼
 Class 4  workspaces: infrastructure → database → application   (1 environment: dev)
                                               ▲
 Class 5  policies ──check every plan of───────┘

 Class 6  stacks: infrastructure → database → application        (3 environments: dev, qa, prod)
                  uses the registry modules and the OIDC provider from class 3

 Class 7  pull request ──▶ checks (fmt, validate, class 2 tests) + plans ──▶ review ──▶ merge
                           merge ──▶ pr-demo-dev applies by itself, pr-demo-prod waits for approval
```

---

## Before the first class

### Accounts

| Account | Notes |
|---|---|
| **AWS** | Your own account. Your user needs admin rights (classes 3 and 6 create IAM roles). |
| **GitHub** | Free account |
| **HCP Terraform** | Free account at [app.terraform.io](https://app.terraform.io). Create an **organization**. |

### Tools

| Tool | Check it works |
|---|---|
| Terraform **1.13 or newer** (this course uses 1.15.2) | `terraform version` |
| AWS CLI | `aws --version` |
| git | `git --version` |
| VS Code (recommended) | |

### 1. Make your own copy of this repo

The class repo is private, so you cannot fork it. Copy it to your own GitHub account instead.

1. On GitHub, create a new **empty, public** repository named `infrastructure-engineering`
   in your account. Do not add a README. (Public, because class 7's branch protection
   needs it on GitHub's free plan.)
2. Clone the class repo, then point it at your copy and push:

```bash
git clone https://github.com/Evolve-Cyber-Organization/infrastructure-engineering.git
cd infrastructure-engineering
git remote set-url origin https://github.com/<your-github-name>/infrastructure-engineering.git
git push -u origin main
```

Everything you do in the course happens in **your** copy.

### 2. Connect GitHub to HCP Terraform

Open **Organization Settings → Version Control → Providers**, click **Add a VCS provider**,
and choose **GitHub → GitHub App**. When GitHub asks, allow it to see your copy of the repo.

### 3. Log in to HCP Terraform (`terraform login`)

1. Run `terraform login`. Type `yes` when asked.
2. Your browser opens the **Tokens** page. Give the token a description, such as
   `my laptop`, and click **Generate token**.
3. Copy the token and paste it into the terminal (you will not see it). Press **Enter**.
4. You see `Welcome to HCP Terraform!`.

The token is saved in `~/.terraform.d/credentials.tfrc.json` (Mac/Linux) or
`%APPDATA%\terraform.d\credentials.tfrc.json` (Windows).

> Treat this token like a password. Never put it in a `.tf` file or push it to GitHub.

### 4. Log in to AWS (`aws configure`)

```bash
aws configure                # access key, secret key, region us-east-1
aws sts get-caller-identity  # prints your 12-digit account ID
```

> If your company uses AWS SSO, run `aws configure sso` and `aws sso login` instead.

### 5. Put your own names in the code

This repo uses the teacher's names. Replace them **everywhere** with one search and
replace. In VS Code: **Edit → Replace in Files** (`Cmd+Shift+H` / `Ctrl+Shift+H`).

| Replace | With |
|---|---|
| `Sadykov` | Your HCP Terraform organization name |
| `Evolve-Cyber-Organization` | Your GitHub username (the owner of your copy) |
| `farrukh90` | Your GitHub username (in `.github/CODEOWNERS`) |
| `713287746880` | Your 12-digit AWS account ID |

Then commit and push:

```bash
git add .
git commit -m "use my names"
git push
```

---

## Words to know

| Word | Meaning |
|------|---------|
| **HCP Terraform** | HashiCorp's website that runs Terraform for you (old name: Terraform Cloud) |
| **Organization** | Your account space in HCP Terraform |
| **Project** | A folder in HCP Terraform that groups workspaces and stacks |
| **Module** | A folder of reusable Terraform code |
| **Private registry** | Your organization's own library of modules on `app.terraform.io` |
| **Workspace** | One Terraform configuration with one state file, run by HCP Terraform |
| **Variable set** | Variables you define once and share with many workspaces or stacks |
| **OIDC** | A way to log in to AWS with a short-lived token instead of saved keys |
| **Policy** | A rule that every plan must follow, for example "databases must be private" |
| **Stack** | A group of modules that HCP Terraform deploys together, to many environments |
| **Deployment** | One copy of a stack, like `dev`, `qa` or `prod` |
| **Pull request (PR)** | A request to merge a branch into `main`, where others review the change first |
| **Speculative plan** | A plan-only run that HCP Terraform starts for a pull request. It can never apply. |

---

## Folder rules (all classes)

- **Numbered folders** (`1_...`, `2_...`) run on **your laptop**. Run `terraform apply`
  in them, in order.
- **Folders without a number** run in **HCP Terraform**. You only edit and push.
- Each folder uses the same file names:

| File | What it holds |
|---|---|
| `terraform.tf` | Which providers the code needs |
| `provider.tf` | How the provider logs in |
| `data.tf` | Things the code **looks up** |
| `main.tf` | The resources and modules |
| `variables.tf` | Inputs |
| `locals.tf` | Values worked out from inputs |
| `outputs.tf` | Values the code gives back |

Run every command from the folder the class README tells you. Each lab ends with `cd`
back to the main repo folder.

---

## Clean up at the end of the course

Each class has its own clean-up section. If you did all seven classes, clean up in
**reverse order**:

1. **Class 7:** destroy the 2 `pr-demo` workspaces' resources, then `setup`. Optionally disable the `protect-main` ruleset.
2. **Class 6:** tear down the 3 stacks, then `2_stack` and `1_aws_iam`
3. **Class 5:** `setup`
4. **Class 4:** destroy the 3 workspaces' resources, then `setup`
5. **Class 3:** `2_variable_set`, then `1_aws_oidc` (this deletes the OIDC provider, so do it last)
6. **Class 1:** delete your `vpc`/`rds`/`asg` modules in HCP Terraform → **Registry → Modules → Settings → Delete** (nothing runs in AWS, so there's nothing to destroy)

Class 2 creates nothing, so there is nothing to clean up.
