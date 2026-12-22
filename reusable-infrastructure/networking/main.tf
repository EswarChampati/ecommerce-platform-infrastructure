module "vpc" {
  source = "./modules/vpc"
  vpc_name = var.vpc_name
  vpc_cidr = var.vpc_cidr
  common_tags = var.common_tags
}

module "subnets" {
  source = "./modules/subnets"

  vpc_id = module.vpc.vpc_id
  subnets = var.subnets
  common_tags = var.common_tags
}