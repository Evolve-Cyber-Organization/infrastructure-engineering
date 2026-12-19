# Values come from workspace variables (set by ../setup)
variable "environment" {
  description = "Environment name, for example dev"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "instance_type" {
  description = "Size of the web server"
  type        = string
  default     = "t3.micro"
}

# From the "ssh" variable set (class 3). Leave empty to turn SSH off.
variable "ssh_public_key" {
  description = "Public SSH key for ec2-user"
  type        = string
  default     = null
}

variable "ssh_allowed_cidr" {
  description = "Who may connect on port 22"
  type        = string
  default     = null
}

# The enterprise way (Lab 5): servers in private subnets, login only through SSM.
# private_servers = true needs enable_nat = true on the infrastructure side first.
variable "private_servers" {
  description = "Put the web server in private subnets, with no public IP"
  type        = bool
  default     = false
}

variable "enable_ssm" {
  description = "Allow login with SSM Session Manager. Closes port 22."
  type        = bool
  default     = false
}
