provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "peer" {
  cidr_block           = "10.0.0.0/24"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "peer-vpc"
  }
}

resource "aws_vpc" "base" {
  cidr_block           = "10.1.0.0/24"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "base-vpc"
  }
}

resource "aws_vpc_peering_connection" "pike" {
  vpc_id      = aws_vpc.base.id
  peer_vpc_id = aws_vpc.peer.id

  tags = {
    Name = "pike-peering-connection"
  }
}

output "peer_vpc_id" {
  value = aws_vpc.peer.id
}

output "base_vpc_id" {
  value = aws_vpc.base.id
}

output "peering_connection_id" {
  value = aws_vpc_peering_connection.pike.id
}