provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a VPC with the specified CIDR block
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "MainVPC"
  }
}

# Create a subnet within the VPC
resource "aws_subnet" "main" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "MainSubnet"
  }
}

# Create a network ACL and associate it with the VPC
resource "aws_network_acl" "main" {
  vpc_id = aws_vpc.main.id

  # Ingress rule: Allow TCP traffic from 10.3.0.0/18 on port 80
  ingress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "10.3.0.0/18"
    from_port  = 80
    to_port    = 80
  }

  # Egress rule: Allow TCP traffic to 10.3.0.0/18 on port 443
  egress {
    protocol   = "tcp"
    rule_no    = 200
    action     = "allow"
    cidr_block = "10.3.0.0/18"
    from_port  = 443
    to_port    = 443
  }

  tags = {
    Name = "MainNACL"
  }
}

# Associate the network ACL with the subnet
resource "aws_network_acl_association" "main" {
  subnet_id      = aws_subnet.main.id
  network_acl_id = aws_network_acl.main.id
}