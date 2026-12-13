# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# VPC 1: "peer"
resource "aws_vpc" "peer" {
  cidr_block           = "10.0.0.0/24"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "peer"
  }
}

# VPC 2: "base"
resource "aws_vpc" "base" {
  cidr_block           = "10.1.0.0/24"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "base"
  }
}

# VPC Peering Connection: "pike"
resource "aws_vpc_peering_connection" "pike" {
  vpc_id        = aws_vpc.base.id
  peer_vpc_id   = aws_vpc.peer.id
  auto_accept   = true

  tags = {
    Name = "pike"
  }
}

# Requester Side Peering Connection Options
resource "aws_vpc_peering_connection_options" "requester" {
  vpc_peering_connection_id = aws_vpc_peering_connection.pike.id
  vpc_id                    = aws_vpc.base.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

# Accepter Side Peering Connection Options
resource "aws_vpc_peering_connection_options" "accepter" {
  vpc_peering_connection_id = aws_vpc_peering_connection.pike.id
  vpc_id                    = aws_vpc.peer.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}