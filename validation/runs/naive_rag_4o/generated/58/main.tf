provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "kinesis_analytics_policy" {
  name        = "kinesis-analytics-policy"
  description = "Policy for Kinesis Analytics Application to access resources"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords",
          "kinesis:ListStreams",
          "s3:GetObject",
          "s3:ListBucket",
          "logs:PutLogEvents",
          "logs:CreateLogStream",
          "logs:DescribeLogStreams"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
}

resource "aws_s3_bucket" "application_code_bucket" {
  bucket = "flink-application-code-bucket"
  acl    = "private"
}

resource "aws_s3_bucket_object" "application_code" {
  bucket = aws_s3_bucket.application_code_bucket.id
  key    = "flink-application-code.zip"
  source = "path/to/your/flink-application-code.zip"
}

resource "aws_kinesisanalyticsv2_application" "flink_application" {
  name                = "flink-application"
  runtime_environment = "FLINK-1_15"
  service_execution_role = aws_iam_role.kinesis_analytics_role.arn

  application_code_configuration {
    code_content_type = "ZIPFILE"
    code_content {
      s3_content_location {
        bucket_arn = aws_s3_bucket.application_code_bucket.arn
        file_key   = aws_s3_bucket_object.application_code.key
      }
    }
  }

  cloudwatch_logging_options {
    log_stream_arn = aws_cloudwatch_log_stream.flink_log_stream.arn
  }

  tags = {
    Environment = "Development"
    Project     = "FlinkAnalytics"
  }
}

resource "aws_cloudwatch_log_group" "flink_log_group" {
  name = "flink-application-log-group"
}

resource "aws_cloudwatch_log_stream" "flink_log_stream" {
  name           = "flink-application-log-stream"
  log_group_name = aws_cloudwatch_log_group.flink_log_group.name
}