provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "firehose_backup" {
  bucket = "firehose-backup-bucket-${random_string.suffix.id}"
}

resource "random_string" "suffix" {
  length  = 8
  special = false
}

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

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose-opensearch-policy"
  description = "Policy for Kinesis Firehose to access OpenSearch Serverless and S3"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "es:ESHttpPut",
          "es:ESHttpPost",
          "es:ESHttpGet"
        ]
        Resource = "arn:aws:es:us-east-1:123456789012:domain/my-opensearch-serverless-domain/*"
      },
      {
        Effect   = "Allow"
        Action   = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.firehose_backup.arn,
          "${aws_s3_bucket.firehose_backup.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

resource "aws_kinesis_firehose_delivery_stream" "firehose_to_opensearch" {
  name        = "firehose-opensearch-serverless"
  destination = "opensearchserverless"

  opensearchserverless_configuration {
    collection_endpoint = "https://my-opensearch-serverless-endpoint.us-east-1.aoss.amazonaws.com"
    index_name          = "my-index"
    buffering_interval  = 300
    buffering_size      = 5
    retry_duration      = 300
    role_arn            = aws_iam_role.firehose_role.arn

    s3_configuration {
      role_arn           = aws_iam_role.firehose_role.arn
      bucket_arn         = aws_s3_bucket.firehose_backup.arn
      buffering_interval = 300
      buffering_size     = 5
      compression_format = "UNCOMPRESSED"
    }
  }
}