output "vpc_id" {
  value = module.vpc.vpc_id
}

output "vpc_cidr" {
  value = module.vpc.vpc_cidr_block
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "public_subnets" {
  value = module.vpc.public_subnets
}

output "private_subnet_cidrs" {
  value = local.private_subnets
}

output "public_subnet_cidrs" {
  value = local.public_subnets
}

output "nat_public_ips" {
  description = "Public IP of the NAT gateway. Empty when enable_nat is false."
  value       = module.vpc.nat_public_ips
}
