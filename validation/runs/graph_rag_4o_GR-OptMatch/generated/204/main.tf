provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "vpc" {
  cidr_block = "10.0.0.0/16"
}

# Get available availability zones
data "aws_availability_zones" "azs" {
  state = "available"
}

# Create subnets in three availability zones
resource "aws_subnet" "subnet_az1" {
  availability_zone = data.aws_availability_zones.azs.names[0]
  cidr_block        = "10.0.1.0/24"
  vpc_id            = aws_vpc.vpc.id
}

resource "aws_subnet" "subnet_az2" {
  availability_zone = data.aws_availability_zones.azs.names[1]
  cidr_block        = "10.0.2.0/24"
  vpc_id            = aws_vpc.vpc.id
}

resource "aws_subnet" "subnet_az3" {
  availability_zone = data.aws_availability_zones.azs.names[2]
  cidr_block        = "10.0.3.0/24"
  vpc_id            = aws_vpc.vpc.id
}

# Create a security group for the MSK cluster
resource "aws_security_group" "msk_sg" {
  vpc_id = aws_vpc.vpc.id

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

# Create a KMS key for encryption at rest
resource "aws_kms_key" "msk_kms" {
  description = "KMS key for MSK encryption at rest"
}

# Create an S3 bucket for MSK logs
resource "aws_s3_bucket" "msk_logs" {
  bucket = "msk-logs-bucket-example"
}

# Enable server access logging for the S3 bucket
resource "aws_s3_bucket_logging" "msk_logs" {
  bucket        = aws_s3_bucket.msk_logs.id
  target_bucket = aws_s3_bucket.msk_logs.id
  target_prefix = "logs/"
}

# Create the MSK cluster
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
      s3 {
        enabled = true
        bucket  = aws_s3_bucket.msk_logs.id
        prefix  = "msk-logs/"
      }
    }
  }

  tags = {
    Environment = "Production"
  }
}

output "msk_cluster_arn" {
  value = aws_msk_cluster.msk_cluster.arn
}

output "msk_cluster_bootstrap_brokers" {
  value = aws_msk_cluster.msk_cluster.bootstrap_brokers
}