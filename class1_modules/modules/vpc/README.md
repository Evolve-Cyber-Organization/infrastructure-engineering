# vpc

Creates an AWS VPC with public and private subnets across the region's
availability zones, and optionally a single NAT gateway. A thin wrapper around
[`terraform-aws-modules/vpc/aws`](https://registry.terraform.io/modules/terraform-aws-modules/vpc/aws).

<!--
Class 1 exercise — grow this README one small section per version:
  v1.1.0  add a "## Usage" example
  v1.2.0  add a "## Inputs" table (name, cidr, enable_nat)
  v1.3.0  add an "## Outputs" table (vpc_id, private_subnets, ...)
Each edit is a real change the registry page will show for that version.
-->
