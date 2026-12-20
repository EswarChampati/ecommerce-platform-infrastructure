variable "vpc_name" {
  description = "Name of the vpc"
  type = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type = string
}

variable "common_tags" {
  description = "Common infra tags"
  type = map(string)
  default = {}
}