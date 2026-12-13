provider "aws" {
  region = "us-east-1"
}

# Create a VPC for the subnets
resource "aws_vpc" "example" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "example-vpc"
  }
}

# Create two subnets in different availability zones
resource "aws_subnet" "example" {
  count                   = 2
  vpc_id                  = aws_vpc.example.id
  cidr_block              = cidrsubnet(aws_vpc.example.cidr_block, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = false
  tags = {
    Name = "example-subnet-${count.index + 1}"
  }
}

# Data source to fetch availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Create a Neptune subnet group
resource "aws_neptune_subnet_group" "example" {
  name       = "example-neptune-subnet-group"
  subnet_ids = aws_subnet.example[*].id
  tags = {
    Name = "example-neptune-subnet-group"
  }
}