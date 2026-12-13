provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name               = "kinesis_analytics_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_iam_policy" "kinesis_analytics_policy" {
  name        = "kinesis_analytics_policy"
  description = "Policy for Kinesis Analytics application to access logs and Kinesis streams"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetRecords",
          "kinesis:GetShardIterator"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kinesis_analytics_attachment" {
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
  role       = aws_iam_role.kinesis_analytics_role.name
}

resource "aws_kinesis_stream" "example_stream" {
  name        = "example-stream"
  shard_count = 1
}

resource "aws_kinesis_analytics_application" "example" {
  name        = "example-analytics-app"
  role_arn   = aws_iam_role.kinesis_analytics_role.arn

  application_code = <<EOF
  CREATE OR REPLACE STREAM "output_stream" (
    "data" VARCHAR(255)
  );

  CREATE OR REPLACE PUMP "output_pump" AS
    INSERT INTO "output_stream"
    SELECT "data" FROM "input_stream";
  EOF

  inputs {
    name_prefix = "input"
    kinesis_stream {
      resource_arn = aws_kinesis_stream.example_stream.arn
      role_arn     = aws_iam_role.kinesis_analytics_role.arn
      format       = "CSV"
      schema {
        column {
          name     = "data"
          sql_type = "VARCHAR(255)"
        }
      }
    }
  }
}

resource "aws_cloudwatch_log_group" "kinesis_log_group" {
  name = "/aws/kinesis/analytics/example"
}

resource "aws_cloudwatch_log_stream" "kinesis_log_stream" {
  name           = "example-log-stream"
  log_group_name = aws_cloudwatch_log_group.kinesis_log_group.name
}

output "kinesis_stream_arn" {
  value = aws_kinesis_stream.example_stream.arn
}

output "kinesis_analytics_app_id" {
  value = aws_kinesis_analytics_application.example.id
}