provider "aws" {
  region = "us-east-1"
}

# Create a VPC with IPv6 CIDR block assignment enabled
resource "aws_vpc" "example" {
  cidr_block                       = "10.1.0.0/16"
  assign_generated_ipv6_cidr_block = true

  tags = {
    Name = "example-vpc"
  }
}

# Create an egress-only internet gateway for the VPC
resource "aws_egress_only_internet_gateway" "pike" {
  vpc_id = aws_vpc.example.id

  tags = {
    Name        = "pike"
    permissions = "true"
  }
}