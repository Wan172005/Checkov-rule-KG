provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis_analytics_role"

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

resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_kinesis_stream" "example_stream" {
  name        = "example-stream"
  shard_count = 1
}

resource "aws_kinesis_analytics_application" "example_app" {
  name        = "example-kinesis-analytics-app"
  role_arn   = aws_iam_role.kinesis_analytics_role.arn

  sql = <<SQL
    SELECT * FROM "example-stream"
SQL

  inputs {
    name_prefix = "example-input"
    
    kinesis_input {
      resource_arn = aws_kinesis_stream.example_stream.arn
      role_arn     = aws_iam_role.kinesis_analytics_role.arn

      schema {
        record_format {
          record_format_type = "JSON"

          mapping_parameters {
            json_mapping_parameters {
              record_row_path = "$"
            }
          }
        }
        record_columns {
          name = "column_name"
          sql_type = "VARCHAR(256)"
        }
      }
    }
  }
}