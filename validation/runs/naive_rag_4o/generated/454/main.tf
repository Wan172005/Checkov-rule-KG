provider "aws" {
  region = "us-west-2"
}

# Create the "peer" VPC
resource "aws_vpc" "peer" {
  cidr_block           = "10.1.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "peer"
  }
}

# Create the "base" VPC
resource "aws_vpc" "base" {
  cidr_block           = "10.2.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "base"
  }
}

# Create the VPC peering connection named "pike"
resource "aws_vpc_peering_connection" "pike" {
  vpc_id      = aws_vpc.peer.id
  peer_vpc_id = aws_vpc.base.id
  auto_accept = true

  tags = {
    Name = "pike"
    pike = "permissions"
  }
}

# Add a route in the "peer" VPC to allow communication with the "base" VPC
resource "aws_route" "peer_to_base" {
  route_table_id         = aws_vpc.peer.main_route_table_id
  destination_cidr_block = aws_vpc.base.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.pike.id
}

# Add a route in the "base" VPC to allow communication with the "peer" VPC
resource "aws_route" "base_to_peer" {
  route_table_id         = aws_vpc.base.main_route_table_id
  destination_cidr_block = aws_vpc.peer.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.pike.id
}