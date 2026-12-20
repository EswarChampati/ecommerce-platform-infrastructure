# This file Contains AWS provider configuration.
provider "aws" { # The local name which we configured will be used here
  region = "ap-south-1"
}

provider "aws" {
  alias  = "ec2"
  region = "us-east-1"
}