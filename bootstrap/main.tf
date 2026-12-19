resource "aws_instance" "ec2" {
  ami           = var.ami
  instance_type = var.instance_type

  key_name = data.aws_key_pair.EC2-keypair.key_name

  tags = {
    Name        = "ecommerce-${var.environment}"
    Environment = var.environment
  }
}