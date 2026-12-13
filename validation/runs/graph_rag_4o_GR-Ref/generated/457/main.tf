# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block                       = "10.0.0.0/16"
  assign_generated_ipv6_cidr_block = false
  enable_dns_support               = true
  enable_dns_hostnames             = true

  tags = {
    Name = "main-vpc"
  }
}

# Create a Network ACL linked to the VPC
resource "aws_network_acl" "main_acl" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main-network-acl"
  }
}

# Ingress Rule: Allow TCP traffic on port 80 (HTTP)
resource "aws_network_acl_rule" "ingress_http" {
  network_acl_id = aws_network_acl.main_acl.id
  rule_number    = 100
  protocol       = "tcp"
  action         = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
  egress         = false
}

# Ingress Rule: Allow TCP traffic on port 443 (HTTPS)
resource "aws_network_acl_rule" "ingress_https" {
  network_acl_id = aws_network_acl.main_acl.id
  rule_number    = 110
  protocol       = "tcp"
  action         = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
  egress         = false
}

# Egress Rule: Allow all outbound TCP traffic
resource "aws_network_acl_rule" "egress_tcp" {
  network_acl_id = aws_network_acl.main_acl.id
  rule_number    = 200
  protocol       = "tcp"
  action         = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 0
  to_port        = 65535
  egress         = true
}

# Egress Rule: Allow all outbound UDP traffic
resource "aws_network_acl_rule" "egress_udp" {
  network_acl_id = aws_network_acl.main_acl.id
  rule_number    = 210
  protocol       = "udp"
  action         = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 0
  to_port        = 65535
  egress         = true
}