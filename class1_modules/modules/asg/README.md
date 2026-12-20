# ASG module

Creates an Auto Scaling group of web servers behind a launch template, wired to
the database stack. Supports optional SSH access and AWS SSM Session Manager
login (no open port, no public IP required).

## Usage

```hcl
module "asg" {
  source  = "app.terraform.io/<YOUR_ORG>/asg/aws"
  version = "1.0.0"

  name                   = "dev-web"
  subnet_ids             = module.vpc.public_subnets
  security_group_id      = aws_security_group.web.id
  db_endpoint            = module.rds.endpoint
  db_password_secret_arn = module.rds.password_secret_arn

  enable_ssm = true   # log in through AWS, no open SSH port
}
```

## Inputs

| Name                     | Description                                                                 | Type   | Default     | Required |
|--------------------------|-----------------------------------------------------------------------------|--------|-------------|:--------:|
| `name`                   | Name of the Auto Scaling group.                                             | string | —           | yes      |
| `subnet_ids`             | Subnets for the web server: public subnets, or private subnets with NAT.    | list(string) | —     | yes      |
| `security_group_id`      | Security group of the web server.                                           | string | —           | yes      |
| `db_endpoint`            | Database host name, from the database stack.                                | string | —           | yes      |
| `db_password_secret_arn` | Secret with the database password, from the database stack.                 | string | —           | yes      |
| `instance_type`          | Size of the web server.                                                     | string | `t3.micro`  | no       |
| `public_ip`              | Give the web server a public IP. Set `false` for private subnets.           | bool   | `true`      | no       |
| `enable_ssm`             | Allow login via SSM Session Manager. Also closes port 22 (SSH only via SSM).| bool   | `false`     | no       |
| `ssh_public_key`         | Public SSH key to log in as `ec2-user`. Leave null to disable SSH.          | string | `null`      | no       |
| `ssh_allowed_cidr`       | Who may connect on port 22, e.g. `203.0.113.10/32`.                         | string | `null`      | no       |

## Outputs

| Name                     | Description                          |
|--------------------------|--------------------------------------|
| `autoscaling_group_name` | Name of the created Auto Scaling group. |
