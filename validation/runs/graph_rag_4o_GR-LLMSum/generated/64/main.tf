provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for Firehose backup
resource "aws_s3_bucket" "firehose_backup" {
  bucket = "firehose-backup-bucket-example"
  acl    = "private"
}

# Create an OpenSearch Serverless collection
resource "aws_opensearchserverless_collection" "example_collection" {
  name = "firehose-osserverless-collection"
}

# Create an IAM role for Firehose
resource "aws_iam_role" "firehose_role" {
  name = "firehose-opensearch-role"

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

# Attach policies to the IAM role for OpenSearch and S3 access
resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose-opensearch-policy"
  description = "Policy for Firehose to access OpenSearch Serverless and S3"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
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
      },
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
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

# Create the Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "example_stream" {
  name        = "example-firehose-stream"
  destination = "opensearchserverless"

  opensearchserverless_configuration {
    collection_endpoint = aws_opensearchserverless_collection.example_collection.collection_endpoint
    role_arn            = aws_iam_role.firehose_role.arn
    index_name          = "example-index"

    s3_configuration {
      role_arn           = aws_iam_role.firehose_role.arn
      bucket_arn         = aws_s3_bucket.firehose_backup.arn
      buffering_size     = 10
      buffering_interval = 300
      compression_format = "GZIP"
    }
  }

  cloudwatch_logging_options {
    enabled         = true
    log_group_name  = "firehose-log-group"
    log_stream_name = "firehose-log-stream"
  }
}

# Create a CloudWatch Log Group for Firehose logging
resource "aws_cloudwatch_log_group" "firehose_log_group" {
  name = "firehose-log-group"
}

# Create a CloudWatch Log Stream for Firehose logging
resource "aws_cloudwatch_log_stream" "firehose_log_stream" {
  name           = "firehose-log-stream"
  log_group_name = aws_cloudwatch_log_group.firehose_log_group.name
}