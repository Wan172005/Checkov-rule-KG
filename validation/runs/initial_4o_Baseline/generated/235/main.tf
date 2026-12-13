provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  
  tags = {
    Name = "MainVPC"
  }
}

resource "aws_egress_only_internet_gateway" "egress_only_igw" {
  vpc_id = aws_vpc.main.id
  
  tags = {
    Name = "EgressOnlyInternetGateway"
  }
}