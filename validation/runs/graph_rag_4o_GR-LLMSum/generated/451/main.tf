provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "example" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "example-vpc"
  }
}

# Create an Internet Gateway
resource "aws_internet_gateway" "example" {
  vpc_id = aws_vpc.example.id

  tags = {
    Name = "example-igw"
  }
}

# Create a public subnet
resource "aws_subnet" "example" {
  vpc_id                  = aws_vpc.example.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "example-public-subnet"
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
  subnet_id     = aws_subnet.example.id
  allocation_id = aws_eip.example.id
  connectivity_type = "public"

  tags = {
    Name = "example-nat-gateway"
  }

  depends_on = [aws_internet_gateway.example]
}