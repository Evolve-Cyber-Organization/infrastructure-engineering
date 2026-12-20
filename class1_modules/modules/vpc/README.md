# VPC module

Creates an AWS VPC with public and private subnets spread across the region's
Availability Zones, and an optional NAT gateway so private subnets can reach the
internet. Wraps the community [`terraform-aws-modules/vpc/aws`](https://registry.terraform.io/modules/terraform-aws-modules/vpc/aws/latest)
module with sensible, low-cost defaults.

## Usage

```hcl
module "vpc" {
  source  = "app.terraform.io/<YOUR_ORG>/vpc/aws"
  version = "1.0.0"

  name       = "dev"
  cidr       = "10.10.0.0/16"
  enable_nat = true
}
```

## Inputs

| Name         | Description                                                        | Type   | Default | Required |
|--------------|--------------------------------------------------------------------|--------|---------|:--------:|
| `name`       | Name of the VPC.                                                   | string | —       | yes      |
| `cidr`       | CIDR block of the VPC, e.g. `10.10.0.0/16`.                        | string | —       | yes      |
| `enable_nat` | Create one NAT gateway so private subnets reach the internet (outbound). Costs ~$0.045/hour. | bool | `false` | no |

## Outputs

| Name                   | Description                                                   |
|------------------------|---------------------------------------------------------------|
| `vpc_id`               | The VPC's ID.                                                 |
| `vpc_cidr`             | The VPC's CIDR block.                                         |
| `public_subnets`       | IDs of the public subnets.                                   |
| `private_subnets`      | IDs of the private subnets.                                  |
| `public_subnet_cidrs`  | CIDR blocks of the public subnets.                           |
| `private_subnet_cidrs` | CIDR blocks of the private subnets.                          |
| `nat_public_ips`       | Public IP(s) of the NAT gateway. Empty when `enable_nat` is `false`. |
