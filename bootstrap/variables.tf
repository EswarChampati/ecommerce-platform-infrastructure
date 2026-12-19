# Declares input variables.

variable "instance_type" {
  description = "Ec2 iinstace Type"
  default     = "t3.micro"
  type        = string
}

variable "ami" {
  description = "ami-id of the EC2 instance"
  default     = "ami-0d95ab50794462f60"
  type        = string
}

variable "environment" {
  type        = string
  default     = "testing"
  description = "Development environment"
}