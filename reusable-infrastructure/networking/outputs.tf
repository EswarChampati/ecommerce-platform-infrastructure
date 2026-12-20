output "vpc_id" {
  description = "VPC ID exposed to the root module"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR exposed to the root module"
  value       = module.vpc.vpc_cidr
}