variable "subnets" {
   description = "subnet configuration"
   type= map(object({
      cidr_block = string
      availability_zone= string
      tier = string
   }))
}

variable "common_tags" {
  description = "Common resource tags"
  type = map(string)
  default = {}
}

variable "vpc_id" {
  type = string
  description = "VPC ID where subnets will be created"
}