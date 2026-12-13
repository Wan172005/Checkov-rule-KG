provider "aws" {
  region = "us-east-1"
}

# IAM Policy for Firehose to assume
data "aws_iam_policy_document" "firehose_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# IAM Role for Firehose
resource "aws_iam_role" "firehose_role" {
  name               = "firehose_http_endpoint_role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json
}

# HTTP Endpoint Destination Configuration
resource "aws_kinesis_firehose_delivery_stream" "http_endpoint_stream" {
  name        = "terraform-kinesis-firehose-http-endpoint-stream"
  destination = "http_endpoint"

  http_endpoint_configuration {
    role_arn = aws_iam_role.firehose_role.arn
    url      = "https://example-http-endpoint.com" # Replace with your HTTP endpoint URL

    buffering_hints {
      size_in_mbs = 5
      interval_in_seconds = 300
    }

    retry_options {
      duration_in_seconds = 300
    }

    s3_backup_mode = "FailedDataOnly"

    s3_configuration {
      role_arn   = aws_iam_role.firehose_role.arn
      bucket_arn = aws_s3_bucket.backup_bucket.arn
    }
  }
}

# S3 Bucket for Backup
resource "aws_s3_bucket" "backup_bucket" {
  bucket = "tf-http-endpoint-backup-bucket"
}

# S3 Bucket ACL
resource "aws_s3_bucket_acl" "backup_bucket_acl" {
  bucket = aws_s3_bucket.backup_bucket.id
  acl    = "private"
}