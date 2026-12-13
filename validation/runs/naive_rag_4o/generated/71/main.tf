provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_stream" "example_stream" {
  name        = "example-stream"
  shard_count = 1
}

resource "aws_cloudwatch_log_group" "example_log_group" {
  name = "/aws/kinesisanalytics/example-log-group"
}

resource "aws_kinesis_analytics_application" "example_app" {
  name        = "example-kinesis-analytics-app"
  description = "A basic Kinesis Analytics Application"

  cloudwatch_logging_options {
    log_stream_arn = aws_cloudwatch_log_group.example_log_group.arn
    role_arn       = aws_iam_role.kinesis_analytics_role.arn
  }

  inputs {
    name_prefix = "example-input"

    kinesis_stream {
      resource_arn = aws_kinesis_stream.example_stream.arn
      role_arn     = aws_iam_role.kinesis_analytics_role.arn
    }

    schema {
      record_format {
        record_format_type = "JSON"
      }

      record_columns {
        name = "example_column"
        sql_type = "VARCHAR(64)"
        mapping = "$.example_column"
      }
    }

    starting_position_configuration {
      starting_position = "LATEST"
    }
  }
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "kinesis_analytics_policy" {
  name = "kinesis-analytics-policy"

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
          "logs:DescribeLogStreams",
          "logs:CreateLogStream"
        ],
        Effect   = "Allow",
        Resource = aws_cloudwatch_log_group.example_log_group.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
}