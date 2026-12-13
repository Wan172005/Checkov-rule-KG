provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "vpc" {
  cidr_block = "192.168.0.0/22"
}

# Get available availability zones
data "aws_availability_zones" "azs" {
  state = "available"
}

# Create subnets in different availability zones
resource "aws_subnet" "subnet_az1" {
  availability_zone = data.aws_availability_zones.azs.names[0]
  cidr_block        = "192.168.0.0/24"
  vpc_id            = aws_vpc.vpc.id
}

resource "aws_subnet" "subnet_az2" {
  availability_zone = data.aws_availability_zones.azs.names[1]
  cidr_block        = "192.168.1.0/24"
  vpc_id            = aws_vpc.vpc.id
}

resource "aws_subnet" "subnet_az3" {
  availability_zone = data.aws_availability_zones.azs.names[2]
  cidr_block        = "192.168.2.0/24"
  vpc_id            = aws_vpc.vpc.id
}

# Create a security group for MSK
resource "aws_security_group" "msk_sg" {
  vpc_id = aws_vpc.vpc.id
}

# Create an S3 bucket for MSK logs
resource "aws_s3_bucket" "msk_logs_bucket" {
  bucket = "msk-logs-bucket-example"
}

# Set ACL for the S3 bucket
resource "aws_s3_bucket_acl" "msk_logs_bucket_acl" {
  bucket = aws_s3_bucket.msk_logs_bucket.id
  acl    = "log-delivery-write"
}

# Create an IAM role for MSK log delivery
data "aws_iam_policy_document" "msk_assume_role_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "msk_log_delivery_role" {
  name               = "msk-log-delivery-role"
  assume_role_policy = data.aws_iam_policy_document.msk_assume_role_policy.json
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
    storage_info {
      ebs_storage_info {
        volume_size = 1000
      }
    }
    security_groups = [aws_security_group.msk_sg.id]
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = aws_kms_key.msk_kms_key.arn
  }

  logging_info {
    broker_logs {
      s3 {
        enabled = true
        bucket  = aws_s3_bucket.msk_logs_bucket.id
        prefix  = "logs/msk-"
      }
    }
  }

  tags = {
    Name = "example-msk-cluster"
  }
}

# Create a KMS key for encryption
resource "aws_kms_key" "msk_kms_key" {
  description = "KMS key for MSK encryption"
}

# Enable S3 bucket logging
resource "aws_s3_bucket_logging" "msk_bucket_logging" {
  bucket        = aws_s3_bucket.msk_logs_bucket.id
  target_bucket = aws_s3_bucket.msk_logs_bucket.id
  target_prefix = "access-logs/"
}

output "msk_cluster_bootstrap_brokers_tls" {
  description = "TLS connection host:port pairs for the MSK cluster"
  value       = aws_msk_cluster.msk_cluster.bootstrap_brokers_tls
}

output "msk_cluster_zookeeper_connect_string" {
  description = "Zookeeper connection string for the MSK cluster"
  value       = aws_msk_cluster.msk_cluster.zookeeper_connect_string
}