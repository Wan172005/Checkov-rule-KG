# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a VPC with the specified CIDR block
resource "aws_vpc" "main" {
  cidr_block                       = "10.0.0.0/16"
  enable_dns_support               = true
  enable_dns_hostnames             = true
  assign_generated_ipv6_cidr_block = false

  tags = {
    Name = "main-vpc"
  }
}

# Create a Network ACL associated with the VPC
resource "aws_network_acl" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main-acl"
  }
}

# Ingress Rule: Allow TCP traffic on port 80 (HTTP)
resource "aws_network_acl_rule" "ingress_http" {
  network_acl_id = aws_network_acl.main.id
  rule_number    = 100
  protocol       = "6" # TCP
  rule_action    = "allow"
  egress         = false
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}

# Ingress Rule: Allow TCP traffic on port 22 (SSH)
resource "aws_network_acl_rule" "ingress_ssh" {
  network_acl_id = aws_network_acl.main.id
  rule_number    = 110
  protocol       = "6" # TCP
  rule_action    = "allow"
  egress         = false
  cidr_block     = "0.0.0.0/0"
  from_port      = 22
  to_port        = 22
}

# Egress Rule: Allow all TCP traffic
resource "aws_network_acl_rule" "egress_tcp" {
  network_acl_id = aws_network_acl.main.id
  rule_number    = 200
  protocol       = "6" # TCP
  rule_action    = "allow"
  egress         = true
  cidr_block     = "0.0.0.0/0"
  from_port      = 0
  to_port        = 65535
}