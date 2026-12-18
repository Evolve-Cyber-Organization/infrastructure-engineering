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
