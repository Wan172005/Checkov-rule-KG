provider "aws" {
  region = "us-east-1"
}

# Create a Kinesis Stream
resource "aws_kinesis_stream" "input_stream" {
  name        = "example-input-stream"
  shard_count = 1
}

# IAM Role for Kinesis Analytics Application
data "aws_iam_policy_document" "kinesis_analytics_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["kinesisanalytics.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name               = "kinesis-analytics-role"
  assume_role_policy = data.aws_iam_policy_document.kinesis_analytics_assume_role_policy.json
}

# Attach a policy to allow access to the Kinesis Stream
resource "aws_iam_role_policy" "kinesis_stream_access_policy" {
  name   = "kinesis-stream-access-policy"
  role   = aws_iam_role.kinesis_analytics_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords",
          "kinesis:ListStreams"
        ]
        Effect   = "Allow"
        Resource = aws_kinesis_stream.input_stream.arn
      }
    ]
  })
}

# Create a Kinesis Analytics Application
resource "aws_kinesis_analytics_application" "example" {
  name = "example-kinesis-analytics-app"

  inputs {
    name_prefix = "example-input"

    kinesis_stream {
      resource_arn = aws_kinesis_stream.input_stream.arn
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
}