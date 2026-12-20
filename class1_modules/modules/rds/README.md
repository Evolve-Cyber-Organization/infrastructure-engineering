# RDS module

Creates a managed MySQL database on Amazon RDS, placed in private subnets and
reachable only through the security group you pass in. The master username and
password are generated and stored in AWS Secrets Manager (never in Terraform
state or outputs as plaintext).

## Usage

```hcl
module "rds" {
  source  = "app.terraform.io/<YOUR_ORG>/rds/aws"
  version = "1.0.0"

  name              = "dev"
  subnet_ids        = module.vpc.private_subnets
  security_group_id = aws_security_group.db.id
}
```

## Inputs

| Name                | Description                                             | Type         | Default          | Required |
|---------------------|---------------------------------------------------------|--------------|------------------|:--------:|
| `name`              | Name of the database and its subnet group.              | string       | —                | yes      |
| `subnet_ids`        | Private subnets the database may use.                   | list(string) | —                | yes      |
| `security_group_id` | Security group that controls who can reach MySQL.       | string       | —                | yes      |
| `instance_class`    | Size of the database server.                            | string       | `db.t4g.micro`   | no       |

## Outputs

| Name                   | Description                                                        |
|------------------------|--------------------------------------------------------------------|
| `endpoint`             | Database host name to connect to.                                 |
| `password_secret_arn`  | ARN of the Secrets Manager secret holding the username and password. |
