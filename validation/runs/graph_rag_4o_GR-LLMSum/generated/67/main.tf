provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for Firehose backup
resource "aws_s3_bucket" "firehose_backup" {
  bucket = "firehose-backup-bucket"
}

# Create an OpenSearch domain
resource "aws_opensearch_domain" "example" {
  domain_name = "example-domain"

  cluster_config {
    instance_type = "m6g.large.search"
  }

  ebs_options {
    ebs_enabled = true
    volume_size = 10
  }

  node_to_node_encryption {
    enabled = true
  }

  domain_endpoint_options {
    enforce_https = true
  }
}

# Create a security group for the VPC
resource "aws_security_group" "firehose_sg" {
  name        = "firehose-security-group"
  description = "Security group for Kinesis Firehose"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 443
    to_port     = 443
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

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

# Create subnets for the VPC
resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

# Create an IAM role for Firehose
resource "aws_iam_role" "firehose_role" {
  name = "firehose-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
      }
    ]
  })
}

# Attach policies to the IAM role
resource "aws_iam_policy_attachment" "firehose_policy" {
  name       = "firehose-policy-attachment"
  roles      = [aws_iam_role.firehose_role.name]
  policy_arn = "arn:aws:iam::aws:policy/AmazonOpenSearchServiceFullAccess"
}

resource "aws_iam_policy_attachment" "s3_policy" {
  name       = "s3-policy-attachment"
  roles      = [aws_iam_role.firehose_role.name]
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

# Create the Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "firehose_stream" {
  name        = "firehose-to-opensearch"
  destination = "opensearch"

  opensearch_configuration {
    domain_arn          = aws_opensearch_domain.example.arn
    role_arn            = aws_iam_role.firehose_role.arn
    index_name          = "example-index"
    buffering_size      = 5
    buffering_interval  = 300
    s3_backup_mode      = "AllDocuments"

    s3_configuration {
      role_arn           = aws_iam_role.firehose_role.arn
      bucket_arn         = aws_s3_bucket.firehose_backup.arn
      buffering_size     = 5
      buffering_interval = 300
      compression_format = "GZIP"
    }
  }

  vpc_config {
    role_arn            = aws_iam_role.firehose_role.arn
    security_group_ids  = [aws_security_group.firehose_sg.id]
    subnet_ids          = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
  }

  cloudwatch_logging_options {
    enabled         = true
    log_group_name  = "firehose-log-group"
    log_stream_name = "firehose-log-stream"
  }
}

# Create CloudWatch log group and stream
resource "aws_cloudwatch_log_group" "firehose_log_group" {
  name = "firehose-log-group"
}

resource "aws_cloudwatch_log_stream" "firehose_log_stream" {
  name           = "firehose-log-stream"
  log_group_name = aws_cloudwatch_log_group.firehose_log_group.name
}