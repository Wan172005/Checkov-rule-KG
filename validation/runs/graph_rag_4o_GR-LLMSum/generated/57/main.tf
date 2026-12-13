provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_stream" "input_stream" {
  name        = "example-input-stream"
  shard_count = 1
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

resource "aws_iam_policy" "kinesis_stream_access_policy" {
  name        = "kinesis-stream-access-policy"
  description = "Policy to allow Kinesis Analytics Application to access Kinesis Stream"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords",
          "kinesis:ListShards"
        ],
        Effect   = "Allow",
        Resource = aws_kinesis_stream.input_stream.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_stream_access_policy.arn
}

resource "aws_kinesis_analytics_application" "example_application" {
  name = "example-kinesis-analytics-app"

  inputs {
    name_prefix = "example-prefix"

    kinesis_stream {
      resource_arn = aws_kinesis_stream.input_stream.arn
      role_arn     = aws_iam_role.kinesis_analytics_role.arn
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
}