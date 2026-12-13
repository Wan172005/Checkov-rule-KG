provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_bucket" "firehose_bucket" {
  bucket = "my-firehose-bucket"
  acl    = "private"
}

resource "aws_iam_role" "firehose_role" {
  name = "kinesis_firehose_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_policy"
  description = "IAM policy for Kinesis Firehose to access S3 and Elasticsearch"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.firehose_bucket.arn,
          "${aws_s3_bucket.firehose_bucket.arn}/*"
        ]
        Effect   = "Allow"
      },
      {
        Action   = [
          "es:ESHttpPost",
          "es:ESHttpPut"
        ]
        Resource = "*"
        Effect   = "Allow"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  policy_arn = aws_iam_policy.firehose_policy.arn
  role       = aws_iam_role.firehose_role.name
}

resource "aws_kinesis_firehose_delivery_stream" "firehose_stream" {
  name        = "my-kinesis-firehose"
  destination = "elasticsearch"

  elasticsearch_configuration {
    role_arn          = aws_iam_role.firehose_role.arn
    domain_arn       = "arn:aws:es:us-west-2:123456789012:domain/my-elasticsearch-domain"
    index_prefix     = "firehose-"
    type_name        = "_doc"

    buffering_interval = 300
    buffering_size     = 5

    s3_backup_mode = "AllDocuments"
    s3_configuration {
      bucket_arn = aws_s3_bucket.firehose_bucket.arn
      role_arn   = aws_iam_role.firehose_role.arn

      buffering_interval = 300
      buffering_size     = 5
      
      compression_format = "GZIP"
      prefix            = "backup/"
    }
  }
}