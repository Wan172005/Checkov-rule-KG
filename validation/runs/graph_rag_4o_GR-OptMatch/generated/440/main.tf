# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# Create a VPC with IPv6 enabled
resource "aws_vpc" "main" {
  cidr_block                       = "10.0.0.0/16" # IPv4 CIDR block
  assign_generated_ipv6_cidr_block = true          # Enable IPv6 for the VPC

  tags = {
    Name = "main-vpc"
  }
}

# Create an egress-only internet gateway for the VPC
resource "aws_egress_only_internet_gateway" "pike" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "pike"
    permissions = "true"
  }
}