provider "aws" {
  region = "us-east-1"
}

# Create a Kinesis Stream
resource "aws_kinesis_stream" "example_stream" {
  name        = "example-kinesis-stream"
  shard_count = 1
}

# Create an IAM Role for Kinesis Analytics Application
resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a Policy to the IAM Role
resource "aws_iam_role_policy" "kinesis_analytics_policy" {
  name   = "kinesis-analytics-policy"
  role   = aws_iam_role.kinesis_analytics_role.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords"
        ]
        Effect   = "Allow"
        Resource = aws_kinesis_stream.example_stream.arn
      }
    ]
  })
}

# Create a Kinesis Analytics Application
resource "aws_kinesis_analytics_application" "example_application" {
  name = "example-kinesis-analytics-app"

  inputs {
    name_prefix = "example-input"

    kinesis_stream {
      resource_arn = aws_kinesis_stream.example_stream.arn
      role_arn     = aws_iam_role.kinesis_analytics_role.arn
    }

    schema {
      record_columns {
        mapping  = "$.example"
        name     = "example_column"
        sql_type = "VARCHAR(64)"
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

  code = <<-EOT
    CREATE OR REPLACE STREAM "DESTINATION_SQL_STREAM" (
      "example_column" VARCHAR(64)
    );

    INSERT INTO "DESTINATION_SQL_STREAM"
    SELECT STREAM "example_column"
    FROM "SOURCE_SQL_STREAM_001";
  EOT
}