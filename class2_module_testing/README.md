# Class 2: Test Modules with `terraform test`

**Goal:** you can prove that the modules from class 1 do what they promise, without
creating anything in AWS.

| | |
|---|---|
| **Length** | About 1 hour |
| **AWS cost** | $0. Tests use a **mock** AWS provider. No AWS account is needed. |
| **Before this class** | Class 1 |

---

## What you will learn

1. What a **test file** (`.tftest.hcl`) is
2. How `run` blocks and `assert` blocks work
3. The difference between `command = plan` and `command = apply` in a test
4. How a **mock provider** fakes AWS, so tests are free and fast
5. How to read a failing test, and how tests catch mistakes before they reach users

---

## Concepts

### What a test looks like

```hcl
run "database_is_private" {          # one test
  command = plan                     # plan only, or apply

  module {
    source = "../class1_modules/modules/rds"   # the module under test
  }

  assert {                           # what must be true
    condition     = aws_db_instance.this.publicly_accessible == false
    error_message = "The database must not be reachable from the internet."
  }
}
```

- A **test file** ends in `.tftest.hcl` and lives in the `tests/` folder.
- Each **`run`** block is one test. It runs the module with some inputs.
- Each **`assert`** checks one thing. If `condition` is false, the test fails with `error_message`.
- **`variables`** blocks give inputs, for the whole file or for one `run`.

### Mock providers

Normally `apply` creates real AWS resources. A **mock provider** pretends to be AWS:
it accepts every request and makes up fake IDs. That means tests are:

- **Free:** nothing is created in AWS
- **Fast:** a few seconds
- **Safe:** no AWS login needed

When the module needs a specific fake value, you set it:

```hcl
mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a", "us-east-1b", "us-east-1c"]
    }
  }
}
```

### `plan` vs `apply` in a test

| | `command = plan` | `command = apply` |
|---|---|---|
| What it checks | Values you set in the code | Also values AWS fills in, such as IDs and outputs |
| With a mock provider | Fast | Also fast, and still free |

---

## Folder

```
class2_module_testing/
└── tests/
    ├── vpc.tftest.hcl   5 tests: subnet count and CIDRs, NAT off by default, one NAT when on
    ├── rds.tftest.hcl   4 tests: private, encrypted, managed password, outputs
    └── asg.tftest.hcl   6 tests: secret access, boot script, SSH off by default, SSH only from one address,
                         SSM closes port 22 and adds its policy, SSM off by default
```

---

## Lab 1: Run the tests

```bash
cd class2_module_testing
terraform init
terraform test
cd ..
```

**Check:** the last line says `Success! 15 passed, 0 failed.`

To run one file only:

```bash
terraform test -filter=tests/rds.tftest.hcl
```

---

## Lab 2: Break a module, watch a test catch it

1. In `class1_modules/modules/rds/main.tf`, change `publicly_accessible = false` to `true`.
2. Run `terraform test` again.

**Check:** `database_is_private` fails, and you see its `error_message`.

3. Change it back to `false`. Run the tests again. All pass.

> Ask: who would you rather have find this mistake, a test or a customer?

---

## Lab 3: Write your own test

Add this test to `tests/vpc.tftest.hcl`. Fill in the blank so it passes.

```hcl
run "vpc_cidr_is_passed_through" {
  command = apply

  module {
    source = "../class1_modules/modules/vpc"
  }

  assert {
    condition     = output.vpc_cidr == "______"
    error_message = "The VPC must use the CIDR it was given."
  }
}
```

> Answer: `10.10.0.0/16`, the CIDR from the `variables` block at the top of the file.
> A mock provider keeps every value **you give**, like the CIDR, and only makes up the
> values **AWS would create**, like `vpc_id`.

> Ask: would `output.vpc_id == "vpc-123"` be a good test with a mock? Why not?

---

## Clean up

Nothing to clean up. Tests create nothing.

## Homework

1. Write a test for `modules/rds` that checks the database engine is `mysql`.
2. Write a test for `modules/asg` that checks `instance_type` can be changed to `t3.small`.
3. When would you **not** use a mock provider?
