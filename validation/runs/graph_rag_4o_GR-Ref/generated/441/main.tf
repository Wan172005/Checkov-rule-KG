provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block                       = "10.0.0.0/16"
  assign_generated_ipv6_cidr_block = true
  enable_dns_support               = true
  enable_dns_hostnames             = true

  tags = {
    Name = "main-vpc"
  }
}

resource "aws_egress_only_internet_gateway" "egress_ipv6" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "egress-only-gateway"
  }
}

resource "aws_security_group" "ipv6_egress_only" {
  name        = "ipv6-egress-only-sg"
  description = "Security group for egress-only internet gateway"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "ipv6-egress-only-sg"
  }
}

resource "aws_vpc_security_group_egress_rule" "allow_ipv6_outbound" {
  security_group_id = aws_security_group.ipv6_egress_only.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1" # Allow all protocols
}