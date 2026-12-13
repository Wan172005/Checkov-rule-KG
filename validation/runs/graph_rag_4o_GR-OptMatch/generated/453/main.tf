provider "aws" {
  region = "us-east-1"
}

# Create the first VPC (peer)
resource "aws_vpc" "peer" {
  cidr_block           = "10.0.0.0/24"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "peer"
  }
}

# Create the second VPC (base)
resource "aws_vpc" "base" {
  cidr_block           = "10.1.0.0/24"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "base"
  }
}

# Establish the VPC peering connection (pike)
resource "aws_vpc_peering_connection" "pike" {
  vpc_id        = aws_vpc.base.id
  peer_vpc_id   = aws_vpc.peer.id
  auto_accept   = true

  tags = {
    Name = "pike"
  }
}