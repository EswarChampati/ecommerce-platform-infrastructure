resource "aws_instance" "ec2" {
  ami           = var.ami
  instance_type = var.instance_type

  key_name = data.aws_key_pair.EC2-keypair.key_name

  tags = {
    Name        = "ecommerce-${var.environment}"
    Environment = var.environment
  }
}


resource "aws_instance" "ec2_diff_provider" {
  provider = aws.ec2

  ami           = "ami-03bb220679d2049ac"
  instance_type = var.instance_type

  tags = {
    Name        = "ecommerce-${var.environment}"
    Environment = var.environment
  }
}


# 1. Create S3 bucket for Terraform state
resource "aws_s3_bucket" "terraform_state" {
  bucket = "ecommerce-platform-terraform-state-management-123"

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name        = "Terraform-Remote-State"
    Environment = "Shared"
    ManagedBy   = "Terraform"
  }
}
