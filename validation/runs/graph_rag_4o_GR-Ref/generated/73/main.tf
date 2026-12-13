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

# IAM Role for Kinesis Analytics Application
data "aws_iam_policy_document" "kinesis_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["kinesisanalytics.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "kinesis_role" {
  name               = "kinesis-analytics-role"
  assume_role_policy = data.aws_iam_policy_document.kinesis_assume_role_policy.json
}

resource "aws_iam_role_policy" "kinesis_logging_policy" {
  name = "kinesis-logging-policy"
  role = aws_iam_role.kinesis_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = "logs:PutLogEvents"
        Effect   = "Allow"
        Resource = aws_cloudwatch_log_stream.kinesis_log_stream.arn
      },
      {
        Action   = "logs:CreateLogStream"
        Effect   = "Allow"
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
    role_arn       = aws_iam_role.kinesis_role.arn
  }

  start_application = true
}