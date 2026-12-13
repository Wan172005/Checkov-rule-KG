# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create a VPC with IPv6 enabled
resource "aws_vpc" "example" {
  cidr_block                       = "10.0.0.0/16"
  assign_generated_ipv6_cidr_block = true

  tags = {
    Name = "example-vpc"
  }
}

# Create an egress-only Internet Gateway for IPv6 traffic
resource "aws_egress_only_internet_gateway" "example" {
  vpc_id = aws_vpc.example.id

  tags = {
    Name = "example-egress-only-igw"
  }
}

# Create a subnet within the VPC
resource "aws_subnet" "example" {
  vpc_id                           = aws_vpc.example.id
  cidr_block                       = "10.0.1.0/24"
  ipv6_cidr_block                  = cidrsubnet(aws_vpc.example.ipv6_cidr_block, 8, 1)
  assign_ipv6_address_on_creation  = true

  tags = {
    Name = "example-subnet"
  }
}