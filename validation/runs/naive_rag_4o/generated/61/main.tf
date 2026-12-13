provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose_to_elasticsearch_role"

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
  name        = "firehose_to_elasticsearch_policy"
  description = "Policy for Kinesis Firehose to interact with Elasticsearch and S3"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = [
          "es:DescribeElasticsearchDomain",
          "es:DescribeElasticsearchDomains",
          "es:DescribeElasticsearchDomainConfig",
          "es:ESHttpPost"
        ],
        Resource = "*"
      },
      {
        Effect   = "Allow",
        Action   = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ],
        Resource = "*"
      },
      {
        Effect   = "Allow",
        Action   = [
          "logs:PutLogEvents",
          "logs:CreateLogStream",
          "logs:CreateLogGroup"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

resource "aws_s3_bucket" "firehose_backup_bucket" {
  bucket = "firehose-backup-bucket-example"
  acl    = "private"
}

resource "aws_kinesis_firehose_delivery_stream" "firehose_to_elasticsearch" {
  name        = "firehose-to-elasticsearch"
  destination = "elasticsearch"

  elasticsearch_configuration {
    role_arn       = aws_iam_role.firehose_role.arn
    domain_arn     = "arn:aws:es:us-east-1:123456789012:domain/example-domain" # Replace with your Elasticsearch domain ARN
    index_name     = "example-index"
    type_name      = "" # Types are deprecated in OpenSearch 1.1; leave empty
    buffering_size = 5
    buffering_interval = 300

    s3_backup_mode = "FailedDocumentsOnly"

    cloudwatch_logging_options {
      enabled           = true
      log_group_name    = "firehose-log-group"
      log_stream_name   = "firehose-log-stream"
    }
  }

  s3_configuration {
    role_arn           = aws_iam_role.firehose_role.arn
    bucket_arn         = aws_s3_bucket.firehose_backup_bucket.arn
    buffering_size     = 5
    buffering_interval = 300
    compression_format = "GZIP"

    cloudwatch_logging_options {
      enabled           = true
      log_group_name    = "firehose-log-group"
      log_stream_name   = "firehose-log-stream"
    }
  }
}