provider "aws" {
  region = "us-east-1"
}

# Create the "peer" VPC
resource "aws_vpc" "peer" {
  cidr_block = "10.1.0.0/16"
  tags = {
    Name = "peer"
  }
}

# Create the "base" VPC
resource "aws_vpc" "base" {
  cidr_block = "10.2.0.0/16"
  tags = {
    Name = "base"
  }
}

# Create the VPC peering connection named "pike"
resource "aws_vpc_peering_connection" "pike" {
  vpc_id        = aws_vpc.base.id
  peer_vpc_id   = aws_vpc.peer.id
  auto_accept   = true

  tags = {
    Name = "pike"
    pike = "permissions"
  }
}