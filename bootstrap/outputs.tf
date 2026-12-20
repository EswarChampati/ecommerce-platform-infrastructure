# Defines information Terraform should expose after deployment.

output "ec2_instance_id" {
  value = aws_instance.ec2.id
}

output "ec2-public-ip" {
  value       = aws_instance.ec2.public_ip
  description = "Public Address of the Ec2 machine"
  sensitive   = false
}

output "ec2_diff_provider_ip" {
  value       = aws_instance.ec2_diff_provider.public_ip
  description = "Public address of the Ec2 machien in US-east-1"
}

output "terraform_state_bucket_name" {
  description = "S3 bucket used for Terraform remote state"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "terraform_state_bucket_arn" {
  description = "ARN of the Terraform state bucket"
  value       = aws_s3_bucket.terraform_state.arn
}