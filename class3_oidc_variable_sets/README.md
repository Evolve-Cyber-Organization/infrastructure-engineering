# Class 3: Log In to AWS Without Keys (OIDC), Variable Sets and SSH Keys

**Goal:** HCP Terraform can log in to AWS without any saved keys. Two **variable sets**
share the login and an **SSH key** with every workspace you build in classes 4, 5 and 7.

| | |
|---|---|
| **Length** | About 1.5 hours |
| **AWS cost** | $0. IAM roles and OIDC providers are free. |
| **Before this class** | Class 1 |

---

## What you will learn

1. How **OIDC** lets HCP Terraform log in to AWS with a short-lived token
2. What an IAM **trust policy** is, and how it limits who can log in
3. What a **variable set** is, and how it reaches many workspaces at once
4. How **dynamic credentials** work (`TFC_AWS_PROVIDER_AUTH`, `TFC_AWS_RUN_ROLE_ARN`)
5. How to generate an **SSH key** with Terraform and share only the public half

---

## Concepts

### OIDC: logging in without keys

1. For every run, HCP Terraform creates a short-lived **token**. The token says who is
   asking, for example:
   `organization:Sadykov:project:workspaces:workspace:hello-aws:run_phase:plan`
2. AWS checks the token against the role's **trust policy**.
3. If the check passes, AWS hands back temporary keys that last about 1 hour.

No `AWS_ACCESS_KEY_ID` or `AWS_SECRET_ACCESS_KEY` is saved anywhere.

### The trust policy

```hcl
condition {
  test     = "StringLike"
  variable = "app.terraform.io:sub"
  values   = ["organization:Sadykov:project:workspaces:workspace:*:run_phase:*"]
}
```

This means: **any workspace** (`*`) in the **workspaces** project of the **Sadykov**
organization, in **plan or apply** (`run_phase:*`). Nobody else.

### Variable sets

A **variable set** is a group of variables you define once and attach to many workspaces,
or to a whole project. Every workspace in that project gets the variables automatically.

| Variable set | Variables | Category |
|---|---|---|
| `aws-oidc` | `TFC_AWS_PROVIDER_AUTH = true`, `TFC_AWS_RUN_ROLE_ARN = <role ARN>` | Environment |
| `ssh` | `ssh_public_key`, `ssh_allowed_cidr` | Terraform |

- **Environment** variables are set in the shell of the run. `TFC_AWS_*` turn on dynamic credentials.
- **Terraform** variables fill `variable` blocks in your code.

### SSH keys

Terraform creates a key pair with the `tls` provider:

- The **private key** is saved on your laptop, in `~/.ssh/wordpress-class.pem`. It is never pushed to GitHub (`*.pem` is in `.gitignore`).
- The **public key** goes into the `ssh` variable set. The `asg` module uploads it to AWS and opens port 22 **only for your laptop's IP address**.

> The private key is also in `2_variable_set/terraform.tfstate` on your laptop. Treat
> that file like a password. It is in `.gitignore`.

---

## Folders

```
class3_oidc_variable_sets/
├── 1_aws_oidc/       your laptop: OIDC provider + IAM role for workspaces
├── 2_variable_set/   your laptop: project, 2 variable sets, SSH key, demo workspace
└── hello_aws/        HCP Terraform: a tiny workspace that asks AWS "who am I?"
```

### `1_aws_oidc/`

| File | What it does |
|---|---|
| `data.tf` | Reads the TLS certificate of `app.terraform.io`, your account ID, the **trust policy**, and the extra permissions |
| `main.tf` | Creates the **OIDC provider** (only one per AWS account, reused in class 6), the role `hcp-terraform-workspaces`, and its permissions |
| `outputs.tf` | `role_arn`, `oidc_provider_arn` |

### `2_variable_set/`

| File | What it does |
|---|---|
| `data.tf` | Reads `role_arn` from `1_aws_oidc`'s **state file** (`terraform_remote_state` with `backend = "local"`), finds your GitHub connection, and gets your **public IP** |
| `main.tf` | Creates the `workspaces` project, the `aws-oidc` and `ssh` variable sets, attaches both to the project, generates the SSH key, and creates the `hello-aws` workspace |
| `locals.tf` | Turns your IP into a CIDR, like `203.0.113.10/32` |
| `outputs.tf` | Where your private key was saved, and your IP |

---

## Lab 1: Create the OIDC provider and role

```bash
cd class3_oidc_variable_sets/1_aws_oidc
terraform init
terraform apply
cd ../..
```

**Check:** in the AWS console, open **IAM → Identity providers**. You see
`app.terraform.io`. Open **IAM → Roles → hcp-terraform-workspaces → Trust relationships**
and read the condition.

---

## Lab 2: Create the variable sets and the SSH key

```bash
cd class3_oidc_variable_sets/2_variable_set
terraform init
terraform apply
cd ../..
```

**Check:**

1. In HCP Terraform, open **Settings → Variable sets**. You see `aws-oidc` and `ssh`,
   both applied to the `workspaces` project.
2. On your laptop:
   ```bash
   ls -l ~/.ssh/wordpress-class.pem
   ```
   The file exists, and only you can read it (`-rw-------`).

---

## Lab 3: Prove the login works

1. In HCP Terraform, open **Projects → workspaces → hello-aws**.
2. Click **New run → Start**. When the plan finishes, click **Confirm & apply**.
3. Open the **Outputs** tab.

**Check:** `logged_in_as` looks like
`arn:aws:sts::<account-id>:assumed-role/hcp-terraform-workspaces/...`.
HCP Terraform logged in as the role, with no keys.

> Ask: open `hello_aws/provider.tf`. Where are the AWS keys?

---

## Clean up

**Keep everything until you finish classes 4, 5 and 6.** They need the OIDC provider,
the role and the variable sets. At the end of the course:

```bash
cd class3_oidc_variable_sets/2_variable_set
terraform destroy
cd ../1_aws_oidc
terraform destroy
cd ../..
```

---

## Troubleshooting

| Error or symptom | Cause | Fix |
|---|---|---|
| `EntityAlreadyExists` for the OIDC provider | Your AWS account already has one for `app.terraform.io` | Import it: `terraform import aws_iam_openid_connect_provider.hcp arn:aws:iam::<account-id>:oidc-provider/app.terraform.io` |
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | The project or organization name does not match the trust policy | Check `1_aws_oidc/variables.tf` |
| `2_variable_set` fails reading `terraform_remote_state` | You have not run Lab 1 yet | Run `1_aws_oidc` first |
| `hello-aws` fails: `no valid credential sources` | The `aws-oidc` variable set is not on the project | Check **Settings → Variable sets** |

## Homework

1. Change the trust policy so only the `hello-aws` workspace may log in. What breaks?
2. What is the difference between an **environment** variable and a **Terraform** variable?
3. Why do we share the **public** SSH key, and never the private one?
