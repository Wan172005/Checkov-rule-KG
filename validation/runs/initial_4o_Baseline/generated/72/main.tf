provider "aws" {
  region = "us-west-2"
}

resource "aws_kinesis_stream" "example_stream" {
  name        = "example-stream"
  shard_count = 1
}

resource "aws_kinesisanalyticsv2_application" "example" {
  name      = "example-kinesis-analytics-app"
  runtime_environment = "SQL-1_0"
  service_execution_role_arn = aws_iam_role.kinesis_analytics_role.arn

  sql_application_configuration {
    name = "example-sql-app"

    input {
      name      = "example_input"
      input_schema {
        record_format {
          record_format_type = "JSON"
        }
        record_columns {
          name = "example_column"
          sql_type = "VARCHAR(16)"
          mapping = "$.example_column"
        }
      }

      kinesis_stream {
        resource_arn = aws_kinesis_stream.example_stream.arn
        role_arn     = aws_iam_role.kinesis_analytics_role.arn
      }
    }
  }
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      },
    ]
  })
}

resource "aws_iam_role_policy" "kinesis_analytics_policy" {
  name   = "kinesis-analytics-policy"
  role   = aws_iam_role.kinesis_analytics_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetRecords",
          "kinesis:GetShardIterator",
          "kinesis:ListStreams"
        ]
        Resource = aws_kinesis_stream.example_stream.arn
        Effect   = "Allow"
      },
      {
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:CreateLogGroup"
        ]
        Resource = "*"
        Effect   = "Allow"
      }
    ]
  })
}