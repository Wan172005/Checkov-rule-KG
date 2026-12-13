provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "main-vpc"
  }
}

resource "aws_subnet" "example" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "example-subnet"
  }
}

resource "aws_internet_gateway" "example" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "example-igw"
  }
}

resource "aws_eip" "example" {
  domain = "vpc"

  tags = {
    Name = "example-eip"
  }
}

resource "aws_nat_gateway" "example" {
  allocation_id     = aws_eip.example.id
  subnet_id         = aws_subnet.example.id
  connectivity_type = "private"

  tags = {
    Name = "example-nat-gateway"
    pike = "permissions"
  }

  depends_on = [aws_internet_gateway.example]
}