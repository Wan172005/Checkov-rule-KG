provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "example-vpc"
  }
}

resource "aws_subnet" "example" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "example-subnet"
  }
}

resource "aws_eip" "example" {
  domain = "vpc"

  tags = {
    Name = "example-eip"
  }
}

resource "aws_nat_gateway" "example" {
  subnet_id         = aws_subnet.example.id
  allocation_id     = aws_eip.example.id
  connectivity_type = "private"

  tags = {
    pike = "permissions"
  }
}