variable "name" {
  description = "Name of the database and its subnet group"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets the database may use"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group that controls who can reach MySQL"
  type        = string
}

variable "instance_class" {
  description = "Size of the database server"
  type        = string
  default     = "db.t4g.micro"
}
