provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "firehose_backup" {
  bucket = "firehose-backup-bucket"
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose-role"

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
  name        = "firehose-policy"
  description = "Policy for Kinesis Firehose to access Elasticsearch and S3"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "es:DescribeElasticsearchDomain",
          "es:DescribeElasticsearchDomains",
          "es:DescribeElasticsearchDomainConfig",
          "es:ESHttpPost",
          "es:ESHttpPut"
        ],
        Effect   = "Allow",
        Resource = "*"
      },
      {
        Action = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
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

resource "aws_kinesis_firehose_delivery_stream" "elasticsearch_stream" {
  name        = "elasticsearch-firehose-stream"
  destination = "elasticsearch"

  elasticsearch_configuration {
    role_arn           = aws_iam_role.firehose_role.arn
    domain_arn         = "arn:aws:es:us-east-1:123456789012:domain/my-elasticsearch-domain"
    index_name         = "my-index"
    type_name          = "_doc"
    buffering_size     = 5
    buffering_interval = 300
    s3_backup_mode     = "FailedDocumentsOnly"

    s3_configuration {
      role_arn           = aws_iam_role.firehose_role.arn
      bucket_arn         = aws_s3_bucket.firehose_backup.arn
      buffering_size     = 5
      buffering_interval = 300
      compression_format = "GZIP"
    }

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = "firehose-log-group"
      log_stream_name = "firehose-log-stream"
    }
  }
}