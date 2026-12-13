provider "aws" {
  region = "us-west-2"
}

# VPC 1: Peer VPC
resource "aws_vpc" "peer" {
  cidr_block = "10.0.0.0/24"
  tags = {
    Name = "peer-vpc"
  }
}

# VPC 2: Base VPC
resource "aws_vpc" "base" {
  cidr_block = "10.1.0.0/24"
  tags = {
    Name = "base-vpc"
  }
}

# VPC Peering Connection: Pike
resource "aws_vpc_peering_connection" "pike" {
  vpc_id      = aws_vpc.base.id
  peer_vpc_id = aws_vpc.peer.id
  auto_accept = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  requester {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    Name = "pike-peering-connection"
  }
}

# Route for Peer VPC to Base VPC
resource "aws_route" "peer_to_base" {
  route_table_id         = aws_vpc.peer.main_route_table_id
  destination_cidr_block = aws_vpc.base.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.pike.id
}

# Route for Base VPC to Peer VPC
resource "aws_route" "base_to_peer" {
  route_table_id         = aws_vpc.base.main_route_table_id
  destination_cidr_block = aws_vpc.peer.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.pike.id
}