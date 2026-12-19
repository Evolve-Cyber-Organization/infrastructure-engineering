variable "name" {
  description = "Name of the Auto Scaling group"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets for the web server: public subnets, or private subnets with a NAT gateway"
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

# SSH is optional. Leave both empty (null) to turn it off.
variable "ssh_public_key" {
  description = "Public SSH key to log in to the web server as ec2-user"
  type        = string
  default     = null
}

variable "ssh_allowed_cidr" {
  description = "Who may connect on port 22, for example 203.0.113.10/32"
  type        = string
  default     = null
}

variable "public_ip" {
  description = "Give the web server a public IP. Set false for servers in private subnets."
  type        = bool
  default     = true
}

# SSM Session Manager: log in through AWS, with no open port and no public IP needed
variable "enable_ssm" {
  description = "Allow login with SSM Session Manager. Also closes port 22: SSH then only works through SSM."
  type        = bool
  default     = false
}
