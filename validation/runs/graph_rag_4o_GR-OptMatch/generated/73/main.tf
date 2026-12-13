provider "aws" {
  region = "us-east-1"
}

# Create a CloudWatch Log Group
resource "aws_cloudwatch_log_group" "kinesis_log_group" {
  name = "kinesis-analytics-log-group"
}

# Create a CloudWatch Log Stream
resource "aws_cloudwatch_log_stream" "kinesis_log_stream" {
  name           = "kinesis-analytics-log-stream"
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

# Attach a policy to the IAM Role to allow CloudWatch logging
resource "aws_iam_role_policy" "kinesis_analytics_policy" {
  name   = "kinesis-analytics-policy"
  role   = aws_iam_role.kinesis_analytics_role.id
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
        Resource = aws_cloudwatch_log_stream.kinesis_log_stream.arn
      }
    ]
  })
}

# Create the Kinesis Analytics Application
resource "aws_kinesis_analytics_application" "kinesis_app" {
  name = "basic-kinesis-analytics-app"

  cloudwatch_logging_options {
    log_stream_arn = aws_cloudwatch_log_stream.kinesis_log_stream.arn
    role_arn       = aws_iam_role.kinesis_analytics_role.arn
  }

  # Optional: Start the application (default is false)
  start_application = false
}