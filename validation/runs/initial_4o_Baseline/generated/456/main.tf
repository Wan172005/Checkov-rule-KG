provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_network_acl" "main" {
  vpc_id = aws_vpc.main.id

  ingress {
    protocol   = "tcp"
    from_port  = 80
    to_port    = 80
    cidr_block = "10.3.0.0/18"
    rule_no    = 100
    action     = "allow"
  }

  ingress {
    protocol   = "tcp"
    from_port  = 443
    to_port    = 443
    cidr_block = "10.3.0.0/18"
    rule_no    = 110
    action     = "allow"
  }

  egress {
    protocol   = "tcp"
    from_port  = 443
    to_port    = 443
    cidr_block = "10.3.0.0/18"
    rule_no    = 100
    action     = "allow"
  }

  egress {
    protocol   = "-1"
    rule_no    = 200
    action     = "allow"
  }

  tags = {
    Name = "Main Network ACL"
  }
}