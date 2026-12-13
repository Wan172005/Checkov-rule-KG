# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create a VPC with an IPv6 CIDR block
resource "aws_vpc" "example" {
  cidr_block                       = "10.1.0.0/16"
  assign_generated_ipv6_cidr_block = true

  tags = {
    Name = "example-vpc"
  }
}

# Create an Egress-Only Internet Gateway and attach it to the VPC
resource "aws_egress_only_internet_gateway" "example" {
  vpc_id = aws_vpc.example.id

  tags = {
    Name = "example-egress-only-igw"
  }
}