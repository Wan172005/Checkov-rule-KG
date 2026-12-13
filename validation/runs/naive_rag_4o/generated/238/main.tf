provider "aws" {
  region = "us-east-1"
}

# Create the first VPC
resource "aws_vpc" "vpc1" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "VPC1"
  }
}

# Create the second VPC
resource "aws_vpc" "vpc2" {
  cidr_block           = "10.1.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "VPC2"
  }
}

# Create a VPC peering connection between the two VPCs
resource "aws_vpc_peering_connection" "vpc_peering" {
  vpc_id     = aws_vpc.vpc1.id
  peer_vpc_id = aws_vpc.vpc2.id
  auto_accept = true

  tags = {
    Name = "VPC1-to-VPC2-Peering"
  }
}

# Configure VPC peering connection options for VPC1 (requester)
resource "aws_vpc_peering_connection_options" "requester_options" {
  vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering.id
  vpc_id                    = aws_vpc.vpc1.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

# Configure VPC peering connection options for VPC2 (accepter)
resource "aws_vpc_peering_connection_options" "accepter_options" {
  vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering.id
  vpc_id                    = aws_vpc.vpc2.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}

# Output the VPC IDs and Peering Connection ID
output "vpc1_id" {
  value = aws_vpc.vpc1.id
}

output "vpc2_id" {
  value = aws_vpc.vpc2.id
}

output "vpc_peering_connection_id" {
  value = aws_vpc_peering_connection.vpc_peering.id
}