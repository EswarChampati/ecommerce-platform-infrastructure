resource "aws_subnet" "this" {
   for_each = var.subnets

   vpc_id = var.vpc_id
   cidr_block = each.value.cidr_block
   availability_zone =  each.value.availability_zone
   map_public_ip_on_launch = each.value.tier == "public"

   tags = merge(var.common_tags,{
      Name: each.key
      Tier = each.value.tier
   })
}