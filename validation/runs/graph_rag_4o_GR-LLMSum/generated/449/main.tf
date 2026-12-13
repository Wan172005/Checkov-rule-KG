provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "example-vpc"
  }
}

# Create a subnet in the VPC
resource "aws_subnet" "example" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "example-subnet"
  }
}

# Create an Internet Gateway for public connectivity
resource "aws_internet_gateway" "example" {
  vpc_id = aws_vpc.example.id

  tags = {
    Name = "example-igw"
  }
}

# Allocate an Elastic IP
resource "aws_eip" "example" {
  vpc = true

  tags = {
    Name = "example-eip"
  }
}

# Create a NAT Gateway with public connectivity
resource "aws_nat_gateway" "example" {
  allocation_id = aws_eip.example.id
  subnet_id     = aws_subnet.example.id

  tags = {
    Name = "example-nat-gateway"
    pike = "permissions"
  }

  # Ensure proper ordering with the Internet Gateway
  depends_on = [aws_internet_gateway.example]
}