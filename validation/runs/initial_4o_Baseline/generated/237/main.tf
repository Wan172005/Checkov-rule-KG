provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true
  tags = {
    Name = "main_vpc"
  }
}

resource "aws_subnet" "main" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "main_subnet"
  }
}

resource "aws_network_acl" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main_nacl"
  }
}

resource "aws_network_acl_rule" "ingress_rule_allow_http" {
  network_acl_id = aws_network_acl.main.id
  rule_number     = 100
  protocol       = "tcp"
  action         = "allow"
  egress         = false
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}

resource "aws_network_acl_rule" "ingress_rule_allow_https" {
  network_acl_id = aws_network_acl.main.id
  rule_number     = 110
  protocol       = "tcp"
  action         = "allow"
  egress         = false
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

resource "aws_network_acl_rule" "egress_rule_allow_all" {
  network_acl_id = aws_network_acl.main.id
  rule_number     = 100
  protocol       = "-1"
  action         = "allow"
  egress         = true
  cidr_block     = "0.0.0.0/0"
}