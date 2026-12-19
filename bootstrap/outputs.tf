# Defines information Terraform should expose after deployment.

output "ec2_instance_id" {
  value = aws_instance.ec2.id
}

output "ec2-public-ip" {
  value       = aws_instance.ec2.public_ip
  description = "Public Address of the Ec2 machine"
  sensitive   = false
}