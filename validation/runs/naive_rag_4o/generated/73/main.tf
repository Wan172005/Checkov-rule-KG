provider "aws" {
  region = "us-east-1"
}

# Create a CloudWatch Log Group
resource "aws_cloudwatch_log_group" "kinesis_log_group" {
  name = "/aws/kinesis-analytics/application-log-group"
}

# Create a CloudWatch Log Stream
resource "aws_cloudwatch_log_stream" "kinesis_log_stream" {
  name           = "application-log-stream"
  log_group_name = aws_cloudwatch_log_group.kinesis_log_group.name
}

# Create an IAM Role for Kinesis Analytics Application
resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach a Policy to the IAM Role to Allow CloudWatch Logging
resource "aws_iam_role_policy" "kinesis_analytics_policy" {
  name = "kinesis-analytics-policy"
  role = aws_iam_role.kinesis_analytics_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:PutLogEvents",
          "logs:CreateLogStream",
          "logs:DescribeLogStreams"
        ]
        Resource = [
          aws_cloudwatch_log_group.kinesis_log_group.arn,
          aws_cloudwatch_log_stream.kinesis_log_stream.arn
        ]
      }
    ]
  })
}

# Create a Kinesis Analytics Application
resource "aws_kinesis_analytics_application" "kinesis_app" {
  name        = "basic-kinesis-analytics-app"
  description = "A basic Kinesis Analytics Application with CloudWatch logging"

  cloudwatch_logging_options {
    log_stream_arn = aws_cloudwatch_log_stream.kinesis_log_stream.arn
    role_arn       = aws_iam_role.kinesis_analytics_role.arn
  }

  # Example SQL code for the application
  code = <<SQL
    CREATE OR REPLACE STREAM "DESTINATION_SQL_STREAM" (
      "example_column" VARCHAR(16)
    );
    CREATE OR REPLACE PUMP "STREAM_PUMP" AS INSERT INTO "DESTINATION_SQL_STREAM"
    SELECT STREAM "example_column"
    FROM "SOURCE_SQL_STREAM_001";
  SQL

  start_application = false
}