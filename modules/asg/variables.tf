variable "name" {
  description = "Name of the Auto Scaling group"
  type        = string
}

variable "subnet_ids" {
  description = "Public subnets for the web server"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group of the web server"
  type        = string
}

variable "instance_type" {
  description = "Size of the web server"
  type        = string
  default     = "t3.micro"
}

variable "db_endpoint" {
  description = "Database host name, from the database stack"
  type        = string
}

variable "db_password_secret_arn" {
  description = "Secret with the database password, from the database stack"
  type        = string
}
