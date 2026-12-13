provider "aws" {
  region = "us-west-2"
}

resource "aws_eip" "nat_eip" {
  vpc = true
}

resource "aws_nat_gateway" "my_nat_gateway" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = "subnet-abc12345"

  tags = {
    pike = "permissions"
  }
}

resource "aws_subnet" "my_subnet" {
  vpc_id            = "vpc-abc123"
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}