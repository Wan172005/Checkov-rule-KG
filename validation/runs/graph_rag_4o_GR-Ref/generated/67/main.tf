provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for Backup
resource "aws_s3_bucket" "firehose_backup" {
  bucket = "firehose-backup-bucket-example"

  tags = {
    Name        = "FirehoseBackupBucket"
    Environment = "Dev"
  }
}

# IAM Role for Firehose to interact with OpenSearch and S3
data "aws_iam_policy_document" "firehose_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "firehose_role" {
  name               = "firehose_role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role_policy.json
}

resource "aws_iam_role_policy" "firehose_policy" {
  name = "firehose_policy"
  role = aws_iam_role.firehose_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.firehose_backup.arn,
          "${aws_s3_bucket.firehose_backup.arn}/*"
        ]
      },
      {
        Action = [
          "es:DescribeDomain",
          "es:DescribeDomains",
          "es:DescribeDomainConfig",
          "es:ESHttpPost",
          "es:ESHttpPut"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# IAM Role for VPC Access
data "aws_iam_policy_document" "vpc_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "vpc_role" {
  name               = "firehose_vpc_role"
  assume_role_policy = data.aws_iam_policy_document.vpc_assume_role_policy.json
}

resource "aws_iam_role_policy" "vpc_policy" {
  name = "vpc_policy"
  role = aws_iam_role.vpc_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:CreateNetworkInterface",
          "ec2:DeleteNetworkInterface",
          "ec2:DescribeNetworkInterfaces"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# OpenSearch Serverless Collection
resource "aws_opensearchserverless_collection" "example" {
  name = "example-collection"

  depends_on = [aws_iam_role.firehose_role]
}

# Security Group for VPC
resource "aws_security_group" "firehose_sg" {
  name        = "firehose_sg"
  description = "Security group for Firehose VPC access"
  vpc_id      = "vpc-12345678" # Replace with your VPC ID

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

# Subnet IDs for VPC
resource "aws_subnet" "firehose_subnet" {
  count = 2

  vpc_id                  = "vpc-12345678" # Replace with your VPC ID
  cidr_block              = "10.0.${count.index}.0/24"
  availability_zone       = "us-east-1${count.index + 1}"
  map_public_ip_on_launch = true
}

# Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "firehose_stream" {
  name        = "firehose-to-opensearch"
  destination = "opensearch"

  opensearch_configuration {
    index_name = "example-index"
    role_arn   = aws_iam_role.firehose_role.arn

    s3_configuration {
      role_arn           = aws_iam_role.firehose_role.arn
      bucket_arn         = aws_s3_bucket.firehose_backup.arn
      buffering_size     = 10
      buffering_interval = 300
      compression_format = "GZIP"
    }
  }

  vpc_config {
    role_arn            = aws_iam_role.vpc_role.arn
    security_group_ids  = [aws_security_group.firehose_sg.id]
    subnet_ids          = aws_subnet.firehose_subnet[*].id
  }
}