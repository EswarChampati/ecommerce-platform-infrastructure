output "vpc_id" {
  description = "Created development VPC ID"
  value       = module.networking.vpc_id
}

output "vpc_cidr" {
  description = "Created development VPC CIDR"
  value       = module.networking.vpc_cidr
}