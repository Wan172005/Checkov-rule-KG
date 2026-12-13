provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "firehose_bucket" {
  bucket = "my-firehose-extended-s3-destination"
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose_delivery_role"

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
  name        = "firehose_delivery_policy"
  description = "Policy for Kinesis Firehose to access S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
        Resource = [
          aws_s3_bucket.firehose_bucket.arn,
          "${aws_s3_bucket.firehose_bucket.arn}/*"
        ]
      },
      {
        Action = "logs:PutLogEvents",
        Effect = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

resource "aws_kinesis_firehose_delivery_stream" "firehose_stream" {
  name        = "my-firehose-stream"
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn           = aws_iam_role.firehose_role.arn
    bucket_arn         = aws_s3_bucket.firehose_bucket.arn
    buffering_size     = 10
    buffering_interval = 300
    compression_format = "GZIP"

    cloudwatch_logging_options {
      enabled           = true
      log_group_name    = "firehose-log-group"
      log_stream_name   = "firehose-log-stream"
    }

    data_format_conversion_configuration {
      enabled = true

      output_format_configuration {
        serializer {
          parquet_ser_de {
            block_size_bytes       = 134217728
            page_size_bytes        = 1048576
            compression            = "SNAPPY"
            enable_dictionary_compression = true
            max_padding_bytes      = 0
          }
        }
      }
    }
  }
}

resource "aws_cloudwatch_log_group" "firehose_log_group" {
  name = "firehose-log-group"
}

resource "aws_cloudwatch_log_stream" "firehose_log_stream" {
  name           = "firehose-log-stream"
  log_group_name = aws_cloudwatch_log_group.firehose_log_group.name
}