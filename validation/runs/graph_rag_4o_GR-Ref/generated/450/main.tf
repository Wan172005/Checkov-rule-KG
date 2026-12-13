provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "main-vpc"
  }
}

# Create a Subnet
resource "aws_subnet" "main" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "main-subnet"
  }
}

# Allocate an Elastic IP
resource "aws_eip" "nat_eip" {
  vpc = true

  tags = {
    Name = "nat-eip"
  }
}

# Create a NAT Gateway
resource "aws_nat_gateway" "main" {
  subnet_id         = aws_subnet.main.id
  allocation_id     = aws_eip.nat_eip.id
  connectivity_type = "private"

  tags = {
    Name = "main-nat-gateway"
    pike = "permissions"
  }

  depends_on = [aws_internet_gateway.main]
}

# Create an Internet Gateway (required for VPC public connectivity)
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main-igw"
  }
}