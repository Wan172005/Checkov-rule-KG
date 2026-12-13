provider "aws" {
  region = "us-east-1"
}

# VPC Configuration: Subnets and Security Group
resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example_subnet" {
  count             = 3
  vpc_id            = aws_vpc.example_vpc.id
  cidr_block        = "10.0.${count.index}.0/24"
  availability_zone = element(data.aws_availability_zones.available.names, count.index)
}

resource "aws_security_group" "example_sg" {
  name_prefix = "msk-sg-"
  vpc_id      = aws_vpc.example_vpc.id

  ingress {
    from_port   = 9092
    to_port     = 9092
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Serverless MSK Cluster
resource "aws_msk_serverless_cluster" "example" {
  cluster_name = "serverless-msk-cluster"

  vpc_config {
    subnet_ids         = aws_subnet.example_subnet[*].id
    security_group_ids = [aws_security_group.example_sg.id]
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
    Project     = "MSKServerless"
  }
}

# Data Source for Availability Zones
data "aws_availability_zones" "available" {}