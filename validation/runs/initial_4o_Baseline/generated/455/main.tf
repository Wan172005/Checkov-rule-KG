provider "aws" {
  region = "us-east-1"
}

resource "aws_network_acl" "default_acl" {
  vpc_id = aws_vpc.default_vpc.id

  // Ingress rules
  ingress {
    rule_no    = 100
    protocol   = "tcp"
    rule_action = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 65535
  }

  ingress {
    rule_no    = 101
    protocol   = "icmp"
    rule_action = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = -1
    to_port    = -1
  }

  ingress {
    rule_no    = 102
    protocol   = "udp"
    rule_action = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 65535
  }

  // Egress rules
  egress {
    rule_no    = 100
    protocol   = "tcp"
    rule_action = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 65535
  }

  egress {
    rule_no    = 101
    protocol   = "icmp"
    rule_action = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = -1
    to_port    = -1
  }

  egress {
    rule_no    = 102
    protocol   = "udp"
    rule_action = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 65535
  }
}

resource "aws_vpc" "default_vpc" {
  cidr_block = "10.0.0.0/16"
}