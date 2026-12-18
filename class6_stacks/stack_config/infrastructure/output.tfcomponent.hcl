output "vpc_id" {
  type  = string
  value = component.vpc.vpc_id
}

output "vpc_cidr" {
  type  = string
  value = component.vpc.vpc_cidr
}

output "private_subnets" {
  type  = list(string)
  value = component.vpc.private_subnets
}

output "public_subnets" {
  type  = list(string)
  value = component.vpc.public_subnets
}
