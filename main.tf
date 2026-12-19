terraform {
  required_providers {
    aws = { # The local name of the provider.
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
provider "aws" { # The local name which we configured will be used here
  region = "ap-south-1"
}

data "aws_key_pair" "EC2-keypair" {
  key_name = "TestingKey_ED255"
}

resource "aws_instance" "ec2" {
  ami           = "ami-0d95ab50794462f60"
  instance_type = "t3.micro"
  key_name      = data.aws_key_pair.EC2-keypair.key_name

  tags = {
    Name        = "CloudCart-EC2"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}

output "ec2_instance_id" {
  value = aws_instance.ec2.id
}

output "ec2-public-ip" {
  value       = aws_instance.ec2.public_ip
  description = "Public Address of the Ec2 machine"
  sensitive   = false
}