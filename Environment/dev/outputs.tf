output "terraform_state_bucket_name" {
  description = "S3 bucket used for Terraform remote state"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "terraform_state_bucket_arn" {
  description = "ARN of the Terraform state bucket"
  value       = aws_s3_bucket.terraform_state.arn
}

output "vpc_id" {
  description = "Created development VPC ID"
  value       = module.networking.vpc_id
}

output "vpc_cidr" {
  description = "Created development VPC CIDR"
  value       = module.networking.vpc_cidr
}