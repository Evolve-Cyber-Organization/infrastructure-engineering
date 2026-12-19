variable "environment" {
  description = "dev or prod. Set as a workspace variable by setup/."
  type        = string
}

variable "region" {
  type    = string
  default = "us-east-1"
}

# Lab 2 changes this value in a pull request
variable "message" {
  description = "The text saved in the parameter"
  type        = string
  default     = "hello from version 1"
}
