variable "environment" {
  description = "Deployment name (dev, qa, prod), used in names and tags"
  type        = string
}

variable "region" {
  description = "AWS region for this deployment"
  type        = string
}

variable "role_arn" {
  description = "IAM role HCP Terraform assumes through OIDC"
  type        = string
}

variable "identity_token" {
  description = "OIDC token from the identity_token block"
  type        = string
  ephemeral   = true
}

variable "vpc_id" {
  description = "VPC from the infrastructure stack"
  type        = string
}

variable "public_subnets" {
  description = "Public subnets from the infrastructure stack. The web server lives here by default."
  type        = list(string)
}

variable "private_subnets" {
  description = "Private subnets from the infrastructure stack. Used when private_servers is true."
  type        = list(string)
}

variable "db_endpoint" {
  description = "Database host name from the database stack"
  type        = string
}

variable "db_password_secret_arn" {
  description = "Secret with the database password, from the database stack"
  type        = string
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

# The enterprise way (see the README): servers in private subnets, login only through SSM.
# private_servers = true needs enable_nat = true in the infrastructure stack first.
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
