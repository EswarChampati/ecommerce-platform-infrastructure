module "networking" {
  source = "../../reusable-infrastructure/networking"

  vpc_name = var.vpc_name
  vpc_cidr = var.vpc_cidr
  common_tags = var.common_tags
  subnets = var.subnets
}
