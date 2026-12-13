# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "msk-vpc"
  }
}

# Get Availability Zones
data "aws_availability_zones" "azs" {
  state = "available"
}

# Create Subnets
resource "aws_subnet" "subnet_az1" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = data.aws_availability_zones.azs.names[0]

  tags = {
    Name = "msk-subnet-az1"
  }
}

resource "aws_subnet" "subnet_az2" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = data.aws_availability_zones.azs.names[1]

  tags = {
    Name = "msk-subnet-az2"
  }
}

resource "aws_subnet" "subnet_az3" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = data.aws_availability_zones.azs.names[2]

  tags = {
    Name = "msk-subnet-az3"
  }
}

# Create a Security Group
resource "aws_security_group" "msk_sg" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "msk-security-group"
  }
}

# Create a KMS Key for Encryption
resource "aws_kms_key" "msk_kms" {
  description         = "KMS key for MSK encryption"
  enable_key_rotation = true

  tags = {
    Name = "msk-kms-key"
  }
}

# Create a CloudWatch Log Group
resource "aws_cloudwatch_log_group" "msk_logs" {
  name = "msk-cluster-logs"

  tags = {
    Name = "msk-cloudwatch-log-group"
  }
}

# Create the MSK Cluster
resource "aws_msk_cluster" "msk_cluster" {
  cluster_name           = "example-msk-cluster"
  kafka_version          = "3.2.0"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = [
      aws_subnet.subnet_az1.id,
      aws_subnet.subnet_az2.id,
      aws_subnet.subnet_az3.id,
    ]
    security_groups = [aws_security_group.msk_sg.id]
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = aws_kms_key.msk_kms.arn
  }

  logging_info {
    broker_logs {
      cloudwatch_logs {
        enabled   = true
        log_group = aws_cloudwatch_log_group.msk_logs.name
      }
    }
  }

  tags = {
    Environment = "production"
    Application = "msk-cluster"
  }
}

# Outputs
output "zookeeper_connect_string" {
  value = aws_msk_cluster.msk_cluster.zookeeper_connect_string
}

output "bootstrap_brokers_tls" {
  description = "TLS connection host:port pairs"
  value       = aws_msk_cluster.msk_cluster.bootstrap_brokers_tls
}