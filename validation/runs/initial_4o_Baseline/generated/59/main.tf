provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "firehose_bucket" {
  bucket = "my-kinesis-firehose-bucket"
  acl    = "private"
}

resource "aws_iam_role" "firehose_role" {
  name = "kinesis_firehose_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      }
    ]
  })
}

resource "aws_iam_role_policy" "firehose_policy" {
  name   = "firehose_policy"
  role   = aws_iam_role.firehose_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ]
        Resource = "${aws_s3_bucket.firehose_bucket.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation"
        ]
        Resource = aws_s3_bucket.firehose_bucket.arn
      }
    ]
  })
}

resource "aws_kinesis_firehose_delivery_stream" "s3_delivery_stream" {
  name        = "my-firehose-stream"
  destination = "s3"

  s3_configuration {
    bucket_arn                     = aws_s3_bucket.firehose_bucket.arn
    role_arn                       = aws_iam_role.firehose_role.arn
    buffering_interval              = 300
    buffering_size                 = 5
    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = "firehose-logs"
      log_stream_name = "firehose-stream"
    }
    dynamic_partitioning_configuration {
      enabled = true
    }

    // Fill in necessary fields for extended S3 destination
    prefix                   = "data/"
    compression_format       = "UNCOMPRESSED"
    storage_class            = "STANDARD"
  }
}