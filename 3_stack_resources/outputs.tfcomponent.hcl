output "vpc_id" {
  type  = string
  value = component.vpc.vpc_id
}

output "private_subnets" {
  type  = list(string)
  value = component.vpc.private_subnets
}

output "db_subnet_group" {
  type  = string
  value = component.rds.db_subnet_group_name
}

output "security_group_id" {
  type  = string
  value = component.sg.security_group_id
}
