provider "aws" {
  region = "us-west-2"
}

resource "aws_kinesis_stream" "example_stream" {
  name        = "example-kinesis-stream"
  shard_count = 1
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = {
        Service = "kinesisanalytics.amazonaws.com"
      }
    }]
  })
}

resource "aws_kinesis_analytics_application" "example_app" {
  name = "example-kinesis-analytics-app"

  code {
    sql = <<SQL
SELECT *
FROM "example_input_stream"
SQL
  }

  inputs {
    name_prefix = "example_input_stream"
    kinesis_stream {
      resource_arn = aws_kinesis_stream.example_stream.arn
      role_arn     = aws_iam_role.kinesis_analytics_role.arn
    }
    schema {
      record_format_type = "JSON"
      record_columns {
        name = "column1"
        sql_type = "VARCHAR(64)"
      }
      record_columns {
        name = "column2"
        sql_type = "INTEGER"
      }
    }
  }
}