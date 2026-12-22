output "vpc_id" {
  description = "VPC ID exposed to the root module"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR exposed to the root module"
  value       = module.vpc.vpc_cidr
}

output "subnet_ids" {
  description = "Map of created subnet IDs"
  value = module.subnets.subnet_ids
}