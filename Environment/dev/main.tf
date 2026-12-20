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


module "networking" {
  source = "../../reusable-infrastructure/networking"

  vpc_name = var.vpc_name
  vpc_cidr = var.vpc_cidr

  common_tags = var.common_tags
}