# Class 5: Policy as Code with Sentinel

**Goal:** every plan in the `workspaces` project is checked against your rules before it
can be applied.

| | |
|---|---|
| **Length** | About 1.5 hours |
| **AWS cost** | $0 extra. Uses the class 4 workspaces. |
| **Before this class** | Class 4, with all three workspaces applied |

---

## What you will learn

1. What **policy as code** is, and why teams use it
2. How to write a **Sentinel** policy that reads a Terraform plan
3. The three **enforcement levels**: advisory, soft-mandatory, hard-mandatory
4. How to **test** policies with mock plans (`sentinel test`)
5. How a **policy set** from GitHub reaches every workspace in a project

---

## Concepts

### Why policies?

Code review catches some mistakes. A **policy** catches them **every time**, in every
workspace, before `apply`:

```
plan ──▶ policy check ──▶ apply
            │
            └── fails? the run stops (or warns)
```

### Our three policies

| Policy | Rule | Level |
|---|---|---|
| `allowed-instance-types` | Web servers may only be `t3.micro` or `t3.small` | **soft-mandatory** |
| `rds-not-public` | Databases must not be reachable from the internet | advisory |
| `rds-encrypted` | Database disks must be encrypted | advisory |

### Enforcement levels

| Level | When the policy fails |
|---|---|
| **advisory** | A warning. The run continues. |
| **soft-mandatory** | The run stops. An owner can **override** it. |
| **hard-mandatory** | The run stops. No override. |

> The HCP Terraform **Free** plan allows **1 policy set**, **5 policies**, and only
> **1 mandatory** policy. That is why two of our policies are advisory.

### How a policy reads a plan

```sentinel
import "tfplan/v2" as tfplan

# Find every launch template being created or changed
launch_templates = filter tfplan.resource_changes as _, rc {
	rc.type is "aws_launch_template" and
	(rc.change.actions contains "create" or rc.change.actions contains "update")
}

# Pass only if all of them use an allowed type
main = rule {
	all launch_templates as _, lt {
		lt.change.after.instance_type in ["t3.micro", "t3.small"]
	}
}
```

- `tfplan.resource_changes`: every resource in the plan
- `rc.change.after`: what the resource will look like after the apply
- `main`: the rule that decides pass or fail

---

## Folders

```
class5_policy_as_code/
├── policies/                        HCP Terraform reads this folder from GitHub
│   ├── sentinel.hcl                 which policies, at which level
│   ├── allowed-instance-types.sentinel
│   ├── rds-not-public.sentinel
│   ├── rds-encrypted.sentinel
│   ├── mocks/                       fake plans: one good, one bad
│   └── test/                        a pass test and a fail test for each policy
└── setup/                           your laptop: creates the policy set, attaches it to the project
```

---

## Lab 1: Test the policies on your laptop

1. Install the Sentinel CLI from
   [developer.hashicorp.com/sentinel/install](https://developer.hashicorp.com/sentinel/install).
2. Run the tests:
   ```bash
   cd class5_policy_as_code/policies
   sentinel test
   cd ../..
   ```

**Check:** every policy shows `PASS`, with 2 tests each. The **pass** test uses
`mocks/good-plan.sentinel`. The **fail** test uses `mocks/bad-plan.sentinel` and checks
that the policy **fails** on it.

> Ask: why do we test that a policy **fails** on a bad plan?

---

## Lab 2: Turn the policies on

```bash
cd class5_policy_as_code/setup
terraform init
terraform apply
cd ../..
```

**Check:** in HCP Terraform, open **Settings → Policy sets**. You see `wordpress-rules`,
applied to the `workspaces` project.

Open **application-dev** and start a new run. After the plan you see a **Policy check**
step with three passed policies.

---

## Lab 3: Break a rule

1. Open **application-dev → Variables**. Add a **Terraform variable**:
   `instance_type` = `t3.large`.
2. Start a new run.

**Check:** the plan finishes, then the policy check shows `allowed-instance-types`
**failed**. The run stops with **Policy override** available.

3. Do **not** override. Delete the `instance_type` variable and run again. All policies pass.

> Ask: who should be allowed to override a soft-mandatory policy?

---

## Lab 4: Change a policy

1. In `policies/allowed-instance-types.sentinel`, add `"t3.medium"` to `allowed_types`.
2. Run `sentinel test`. Still passing?
3. Commit and push. HCP Terraform updates the policy set from GitHub by itself.

---

## Clean up

```bash
cd class5_policy_as_code/setup
terraform destroy
cd ../..
```

Then clean up class 4.

---

## Troubleshooting

| Error or symptom | Cause | Fix |
|---|---|---|
| No **Policy check** step in the run | The policy set is not on the project | Check **Settings → Policy sets** |
| `policy set limit reached` | The Free plan allows only 1 policy set | Delete other policy sets in your organization |
| `sentinel: command not found` | The CLI is not installed | See Lab 1 |
| A policy fails on a destroy plan | The policy checks resources that are being deleted | Our policies only check `create` and `update` |

## Homework

1. Write a policy that every RDS database must use `instance_class = "db.t4g.micro"`.
   Add a pass test and a fail test.
2. What is the difference between a **test** (class 2) and a **policy** (class 5)?
