provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose_to_opensearch_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "firehose.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_to_opensearch_policy"
  description = "Policy for Kinesis Firehose to access OpenSearch and S3"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = [
          "es:ESHttpPut",
          "es:ESHttpPost"
        ],
        Resource = "arn:aws:es:us-east-1:123456789012:domain/my-opensearch-domain/*"
      },
      {
        Effect   = "Allow",
        Action   = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ],
        Resource = [
          "arn:aws:s3:::my-firehose-backup-bucket",
          "arn:aws:s3:::my-firehose-backup-bucket/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

resource "aws_s3_bucket" "backup_bucket" {
  bucket = "my-firehose-backup-bucket"
  acl    = "private"
}

resource "aws_kinesis_firehose_delivery_stream" "firehose_to_opensearch" {
  name        = "firehose-to-opensearch"
  destination = "opensearch"

  opensearch_configuration {
    domain_arn          = "arn:aws:es:us-east-1:123456789012:domain/my-opensearch-domain"
    index_name          = "my-index"
    index_rotation_period = "OneDay"
    buffering_interval  = 300
    buffering_size      = 5
    retry_duration      = 300
    role_arn            = aws_iam_role.firehose_role.arn
  }

  s3_configuration {
    role_arn           = aws_iam_role.firehose_role.arn
    bucket_arn         = aws_s3_bucket.backup_bucket.arn
    buffering_interval = 300
    buffering_size     = 5
    compression_format = "UNCOMPRESSED"
  }
}