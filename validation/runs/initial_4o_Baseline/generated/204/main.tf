provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "msk_logging_bucket" {
  bucket = "msk-logging-bucket-123456789"
  acl    = "private"
}

resource "aws_msk_cluster" "example" {
  cluster_name = "example-cluster"
  kafka_version = "2.8.1"
  number_of_broker_nodes = 3

  broker_node_group_info {
    client_subnets = ["subnet-0123456789abcdef0", "subnet-abcdef0123456789"]
    instance_type = "kafka.m5.large"
    
    ebs_volume_size = 100
  }

  logging_info {
    s3 {
      bucket = aws_s3_bucket.msk_logging_bucket.id
      prefix = "msk-logs"
    }
  }

  tags = {
    Name = "example-msk-cluster"
  }
}