provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true
  ipv6_cidr_block = "2001:0db8:1234:5678::/64"
  
  tags = {
    Name = "example_vpc"
  }
}