provider "aws" {
  region = "us-east-1"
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

# Create Subnet 1
resource "aws_subnet" "example1" {
  vpc_id                  = aws_vpc.example.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false
  tags = {
    Name = "example-subnet-1"
  }
}

# Create Subnet 2
resource "aws_subnet" "example2" {
  vpc_id                  = aws_vpc.example.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = false
  tags = {
    Name = "example-subnet-2"
  }
}

# Create a DAX Subnet Group
resource "aws_dax_subnet_group" "example" {
  name       = "custom-dax-subnet-group"
  description = "Custom DAX Subnet Group for example"
  subnet_ids = [
    aws_subnet.example1.id,
    aws_subnet.example2.id
  ]
}