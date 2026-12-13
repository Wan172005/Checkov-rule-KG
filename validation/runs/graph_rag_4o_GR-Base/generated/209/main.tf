provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "msk-serverless-vpc"
  }
}

# Get available availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Create subnets in three availability zones
resource "aws_subnet" "subnet_az1" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]
  tags = {
    Name = "msk-serverless-subnet-az1"
  }
}

resource "aws_subnet" "subnet_az2" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]
  tags = {
    Name = "msk-serverless-subnet-az2"
  }
}

resource "aws_subnet" "subnet_az3" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = data.aws_availability_zones.available.names[2]
  tags = {
    Name = "msk-serverless-subnet-az3"
  }
}

# Create a security group for the MSK cluster
resource "aws_security_group" "msk_sg" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    Name = "msk-serverless-sg"
  }
}

# Create the MSK serverless cluster
resource "aws_msk_serverless_cluster" "serverless_cluster" {
  cluster_name = "example-serverless-msk"

  vpc_config {
    subnet_ids         = [aws_subnet.subnet_az1.id, aws_subnet.subnet_az2.id, aws_subnet.subnet_az3.id]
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
    Project     = "MSK-Serverless"
  }
}

output "msk_serverless_cluster_arn" {
  description = "The ARN of the MSK serverless cluster"
  value       = aws_msk_serverless_cluster.serverless_cluster.arn
}

output "msk_serverless_cluster_name" {
  description = "The name of the MSK serverless cluster"
  value       = aws_msk_serverless_cluster.serverless_cluster.cluster_name
}