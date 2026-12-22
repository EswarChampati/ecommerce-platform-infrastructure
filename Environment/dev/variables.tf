variable "vpc_name" {
  description = "Development VPC name"
  type        = string
}

variable "vpc_cidr" {
  description = "Development VPC CIDR"
  type        = string
}

variable "common_tags" {
  description = "Common tags for development infrastructure"
  type        = map(string)
  default     = {}
}

variable "subnets" {
  description = "Subnet configuration for the VPC"
  type = map(object({
    cidr_block        = string
    availability_zone = string
    tier              = string
  }))
}