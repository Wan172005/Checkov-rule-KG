terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}

# Define the first VPC (peer)
resource "aws_vpc" "peer" {
  cidr_block = "10.0.0.0/24"
  tags = {
    Name = "peer-vpc"
  }
}

# Define the second VPC (base)
resource "aws_vpc" "base" {
  cidr_block = "10.1.0.0/24"
  tags = {
    Name = "base-vpc"
  }
}

# Create the VPC peering connection
resource "aws_vpc_peering_connection" "pike" {
  vpc_id      = aws_vpc.base.id
  peer_vpc_id = aws_vpc.peer.id
  auto_accept = true

  tags = {
    Name = "pike"
    pike = "permissions"
  }
}

# Optional: Add DNS resolution settings for the peering connection
resource "aws_vpc_peering_connection_options" "pike_requester" {
  vpc_peering_connection_id = aws_vpc_peering_connection.pike.id
  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_vpc_peering_connection_options" "pike_accepter" {
  vpc_peering_connection_id = aws_vpc_peering_connection.pike.id
  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}