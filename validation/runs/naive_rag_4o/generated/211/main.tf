provider "aws" {
  region = "us-east-2"
}

# VPC
resource "aws_vpc" "msk_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "msk-vpc"
  }
}

# Subnets
resource "aws_subnet" "msk_subnet" {
  count                   = 2
  vpc_id                  = aws_vpc.msk_vpc.id
  cidr_block              = cidrsubnet(aws_vpc.msk_vpc.cidr_block, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = false
  tags = {
    Name = "msk-subnet-${count.index}"
  }
}

# Security Group
resource "aws_security_group" "msk_sg" {
  name        = "msk-security-group"
  description = "Security group for MSK serverless cluster"
  vpc_id      = aws_vpc.msk_vpc.id

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow inbound traffic from within the VPC
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [aws_vpc.msk_vpc.cidr_block]
  }

  tags = {
    Name = "msk-sg"
  }
}

# MSK Serverless Cluster
resource "aws_msk_serverless_cluster" "msk_cluster" {
  cluster_name = "serverless-msk-cluster"

  vpc_config {
    subnet_ids         = aws_subnet.msk_subnet[*].id
    security_group_ids = [aws_security_group.msk_sg.id]
  }

  client_authentication {
    sasl {
      iam {
        enabled = true
      }
    }
  }

  tags = {
    Environment = "Production"
    Name        = "serverless-msk-cluster"
  }
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}