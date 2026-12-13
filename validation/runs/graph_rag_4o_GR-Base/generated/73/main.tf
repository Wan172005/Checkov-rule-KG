provider "aws" {
  region = "us-east-1"
}

# Create a Kinesis Stream
resource "aws_kinesis_stream" "example_stream" {
  name        = "example-kinesis-stream"
  shard_count = 1
}

# Create a CloudWatch Log Group
resource "aws_cloudwatch_log_group" "example_log_group" {
  name = "/aws/kinesis-analytics/example-log-group"
}

# Create a CloudWatch Log Stream
resource "aws_cloudwatch_log_stream" "example_log_stream" {
  name           = "example-log-stream"
  log_group_name = aws_cloudwatch_log_group.example_log_group.name
}

# Create an IAM Role for Kinesis Analytics Application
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

# Attach IAM Policy to the Role
resource "aws_iam_policy" "kinesis_analytics_policy" {
  name        = "kinesis-analytics-policy"
  description = "Policy for Kinesis Analytics Application to access Kinesis Stream and CloudWatch Logs"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords",
          "kinesis:ListStreams"
        ],
        Effect   = "Allow",
        Resource = aws_kinesis_stream.example_stream.arn
      },
      {
        Action = [
          "logs:PutLogEvents",
          "logs:CreateLogStream",
          "logs:DescribeLogStreams"
        ],
        Effect   = "Allow",
        Resource = [
          aws_cloudwatch_log_group.example_log_group.arn,
          "${aws_cloudwatch_log_group.example_log_group.arn}:*"
        ]
      }
    ]
  })
}

# Attach the Policy to the Role
resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
}

# Create the Kinesis Analytics Application
resource "aws_kinesis_analytics_application" "example_application" {
  name = "example-kinesis-analytics-application"

  inputs {
    name_prefix = "example-input"

    kinesis_stream {
      resource_arn = aws_kinesis_stream.example_stream.arn
      role_arn     = aws_iam_role.kinesis_analytics_role.arn
    }

    parallelism {
      count = 1
    }

    schema {
      record_columns {
        mapping  = "$.example"
        name     = "example_column"
        sql_type = "VARCHAR(8)"
      }

      record_encoding = "UTF-8"

      record_format {
        mapping_parameters {
          json {
            record_row_path = "$"
          }
        }
      }
    }
  }

  cloudwatch_logging_options {
    log_stream_arn = aws_cloudwatch_log_stream.example_log_stream.arn
    role_arn       = aws_iam_role.kinesis_analytics_role.arn
  }
}