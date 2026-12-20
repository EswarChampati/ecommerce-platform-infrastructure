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