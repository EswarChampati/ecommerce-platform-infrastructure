output "subnet_ids" {
  description = "Map of created subnet IDs"
  value = {
    for name, subnet in aws_subnet.this :
    name => subnet.id
  }
}