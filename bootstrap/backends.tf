
terraform {
  backend "s3" {
    bucket       = "ecommerce-platform-terraform-state-management-123"
    key          = "ecommerce/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
